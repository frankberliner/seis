import Foundation
import MLX

// vfg-stream --weights W.safetensors --width W --height H [--factor N] [--format u8|f32] [--precision float16|float32]
//            [--shm PATH]
//
// Pipe protocol, compatible with `mlxdlss framegen-stream --batch 1` from DLSSMac: RGB frames (H*W*3 values) arrive
// on stdin; after every frame except the first, the factor-1 generated frames between it and the previous frame leave
// on stdout. A leading `framegen-stream` argument and `--batch 1` are accepted for drop-in compatibility.
//
// Shared-memory protocol (`--shm PATH`), used by Seis: PATH is a file of W*H*4*factor bytes that both processes map.
// Its first W*H*4 bytes hold the input frame as BGRA8; the factor-1 generated frames follow, also BGRA8 (alpha 255).
// Each command is one byte on stdin: 'f' = a new frame is in the input slot, 'r' = forget the previous frame (the next
// 'f' starts a new pair). Every 'f' is answered with one byte on stdout: 0 = no previous frame yet, nothing written;
// 1 = the generated frames are in their slots. Frames never pass through the pipe, and the BGRA<->RGB reordering runs
// on the GPU, which removes the pipe copies and CPU conversions that cost more than the inference at 1080p.
//
// Differences from upstream: each frame is processed inside an autoreleasepool and read/written through reused
// buffers. Upstream's loop allocates an autoreleased NSData per input frame that is never drained, so the process
// keeps one frame per call forever and, at 60 fps, grows by gigabytes per minute until macOS fills the disk with swap.

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("vfg-stream: \(message)\n".utf8))
    exit(2)
}

var args = Array(CommandLine.arguments.dropFirst())
if args.first == "framegen-stream" { args.removeFirst() }

var weights: URL?
var shmPath: String?
var width = 0, height = 0, factor = 2, bytesPerValue = 1
var precision = FrameGenerator.Precision.float16
var i = 0
while i < args.count {
    let arg = args[i]
    func value() -> String {
        i += 1
        guard i < args.count else { fail("\(arg) needs a value") }
        return args[i]
    }
    switch arg {
    case "--weights": weights = URL(fileURLWithPath: value())
    case "--shm": shmPath = value()
    case "--width": width = Int(value()) ?? 0
    case "--height": height = Int(value()) ?? 0
    case "--factor":
        guard let v = Int(value()), v >= 2 else { fail("--factor must be at least 2") }
        factor = v
    case "--batch":
        guard value() == "1" else { fail("only --batch 1 is supported") }
    case "--format":
        switch value() {
        case "u8": bytesPerValue = 1
        case "f32": bytesPerValue = 4
        default: fail("--format must be u8 or f32")
        }
    case "--precision":
        guard let p = FrameGenerator.Precision(rawValue: value()) else { fail("--precision must be float16 or float32") }
        precision = p
    default: fail("unknown option \(arg)")
    }
    i += 1
}
guard let weights else { fail("--weights is required") }
guard width > 0, height > 0 else { fail("--width and --height are required") }

// Keep MLX's freed-buffer cache bounded; a single 4K frame pair needs well under this.
Memory.cacheLimit = 512 * 1024 * 1024

let generator: FrameGenerator
do { generator = try FrameGenerator(weightsURL: weights, precision: precision) } catch { fail("\(error)") }

let phases = (1..<factor).map { Float($0) / Float(factor) }

if let shmPath {
    runSharedMemory(path: shmPath)
    exit(0)
}

func runSharedMemory(path: String) -> Never {
    let slotBytes = width * height * 4
    let totalBytes = slotBytes * factor
    let fd = open(path, O_RDWR)
    guard fd >= 0 else { fail("cannot open \(path): errno \(errno)") }
    let mapped = mmap(nil, totalBytes, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0)
    close(fd)
    guard let base = mapped, base != MAP_FAILED else { fail("cannot map \(path): errno \(errno)") }

    let swapRB = MLXArray([2, 1, 0] as [Int32])
    let alpha = full([phases.count, height, width, 1], values: MLXArray(UInt8(255)), dtype: .uint8)
    var previous: MLXArray?
    var command: UInt8 = 0

    func reply(_ value: UInt8) {
        var v = value
        writeAll(&v, 1)
    }

    signal(SIGPIPE, SIG_IGN)
    while true {
        let n = read(STDIN_FILENO, &command, 1)
        if n == 0 { exit(0) }
        if n < 0 {
            if errno == EINTR { continue }
            fail("read failed: errno \(errno)")
        }
        if command == UInt8(ascii: "r") {
            previous = nil
            continue
        }
        guard command == UInt8(ascii: "f") else { fail("unknown command \(command)") }
        autoreleasepool {
            // The initializer copies the slot, so the host may overwrite it once this frame is answered.
            let bgra = MLXArray(UnsafeRawBufferPointer(start: base, count: slotBytes), [1, height, width, 4],
                                type: UInt8.self)
            let frame = take(bgra, swapRB, axis: 3).asType(.float32) * (1.0 / 255.0)
            defer { previous = frame }
            guard let prev = previous else {
                eval(frame)
                reply(0)
                return
            }
            let a = concatenated(Array(repeating: prev, count: phases.count), axis: 0)
            let b = concatenated(Array(repeating: frame, count: phases.count), axis: 0)
            let out: MLXArray
            do {
                // One GPU evaluation: synthesis, quantization and the RGB -> BGRA8 reorder.
                let rgb = try generator.interpolationGraph(a, b, phases: phases)
                let rgb8 = (rgb * 255 + 0.5).asType(.uint8)
                out = concatenated([take(rgb8, swapRB, axis: 3), alpha], axis: 3)
                eval(out, frame)
            } catch { fail("\(error)") }
            out.asData(access: .noCopyIfContiguous).data.withUnsafeBytes { raw in
                memcpy(base + slotBytes, raw.baseAddress!, min(raw.count, slotBytes * phases.count))
            }
            reply(1)
        }
    }
}

let frameBytes = width * height * 3 * bytesPerValue
var inBuffer = [UInt8](repeating: 0, count: frameBytes)
var previous: MLXArray?

func readFrame(into buffer: inout [UInt8]) -> Bool {
    var filled = 0
    while filled < frameBytes {
        let n = buffer.withUnsafeMutableBytes { raw in
            read(STDIN_FILENO, raw.baseAddress! + filled, frameBytes - filled)
        }
        if n == 0 {
            if filled == 0 { return false }
            fail("unexpected end of input")
        }
        if n < 0 {
            if errno == EINTR { continue }
            fail("read failed: errno \(errno)")
        }
        filled += n
    }
    return true
}

func writeAll(_ pointer: UnsafeRawPointer, _ count: Int) {
    var written = 0
    while written < count {
        let n = write(STDOUT_FILENO, pointer + written, count - written)
        if n < 0 {
            if errno == EINTR { continue }
            exit(0) // Host closed the pipe.
        }
        written += n
    }
}

signal(SIGPIPE, SIG_IGN)
while readFrame(into: &inBuffer) {
    autoreleasepool {
        let frame: MLXArray = inBuffer.withUnsafeBytes { raw in
            bytesPerValue == 1
                ? MLXArray(raw, [1, height, width, 3], type: UInt8.self).asType(.float32) * (1.0 / 255.0)
                : MLXArray(raw, [1, height, width, 3], type: Float.self)
        }
        defer { previous = frame }
        guard let prev = previous else { return }
        let a = concatenated(Array(repeating: prev, count: phases.count), axis: 0)
        let b = concatenated(Array(repeating: frame, count: phases.count), axis: 0)
        // Both calls evaluate on the GPU; the u8 path quantizes inside the same evaluation.
        let result: MLXArray
        do {
            result = bytesPerValue == 1
                ? try generator.interpolateRGB8(a, b, phases: phases)
                : try generator.interpolate(a, b, phases: phases)
        } catch { fail("\(error)") }
        result.asData(access: .noCopyIfContiguous).data.withUnsafeBytes { raw in
            writeAll(raw.baseAddress!, raw.count)
        }
    }
}
