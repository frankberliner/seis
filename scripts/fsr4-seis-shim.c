// Stand-ins for the ANR mode queries that upstream defines in its CrossOver hook (hook/anr_metalfx.mm),
// which libfsr4_seis.dylib does not include. Seis drives ANR directly and always requests 2x interpolation.
int fsr4_anr_selected_mode(void) { return 1; }
int fsr4_anr_multiplier(void) { return 2; }
