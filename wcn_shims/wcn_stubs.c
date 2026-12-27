/* Minimal SC2331 wcnd ABI shims for Android 10 (no libc symbol shadowing) */
int bt_runcommand(void) { return 0; }
int iwnpi_runcommand(void) { return 0; }
int ifc_init(void) { return 0; }
int ifc_close(void) { return 0; }
int ifc_up(void) { return 0; }
int ifc_down(void) { return 0; }
