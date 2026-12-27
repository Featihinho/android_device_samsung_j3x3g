
#include <errno.h>
#include <fcntl.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

extern "C" {

struct stl_filebuf_base {
    int fd;
    int openmode;
    unsigned char is_open;
    unsigned char pad[3];
};

__attribute__((visibility("default"))) size_t _ZNSt13_Filebuf_base12_M_page_sizeE = 4096;
__attribute__((visibility("default"))) size_t _ZNSt5ctypeIcE2idE = 1;
__attribute__((visibility("default"))) size_t _ZNSt7codecvtIcc9mbstate_tE2idE = 2;

static unsigned char g_dummy_facet[256] = {0};

__attribute__((visibility("default")))
void* _ZNSt12__node_alloc11_M_allocateERj(unsigned int* n) {
    size_t sz = (n && *n > 0) ? *n : 16;
    return malloc(sz);
}

__attribute__((visibility("default")))
void _ZNSt12__node_alloc13_M_deallocateEPvj(void* p, unsigned int) {
    free(p);
}

__attribute__((visibility("default")))
void _ZSt24__stl_throw_length_errorPKc(const char*) {
    abort();
}

__attribute__((visibility("default")))
void _ZSt24__stl_throw_out_of_rangePKc(const char*) {
    abort();
}

__attribute__((visibility("default")))
void _ZNSt6localeC1Ev(void* self) {
    if (self) memset(self, 0, sizeof(void*));
}

__attribute__((visibility("default")))
void _ZNSt6localeC1ERKS_(void* self, const void* other) {
    if (self && other) memcpy(self, other, sizeof(void*));
}

__attribute__((visibility("default")))
void _ZNSt6localeD1Ev(void*) {}

__attribute__((visibility("default")))
void* _ZNSt6localeaSERKS_(void* self, const void* other) {
    if (self && other) memcpy(self, other, sizeof(void*));
    return self;
}

__attribute__((visibility("default")))
const void* _ZNKSt6locale12_M_use_facetERKNS_2idE(const void*, const void*) {
    return g_dummy_facet;
}

__attribute__((visibility("default")))
const void* _ZNKSt6locale12_M_get_facetERKNS_2idE(const void*, const void*) {
    return g_dummy_facet;
}

__attribute__((visibility("default")))
const char* _ZNKSt5ctypeIcE8scan_notENSt10ctype_base4maskEPKcS4_(
        const void*, unsigned int, const char* beg, const char* end) {
    while (beg < end && (*beg == ' ' || *beg == '\t' || *beg == '\n' || *beg == '\r')) {
        ++beg;
    }
    return beg;
}

__attribute__((visibility("default")))
void _ZNSt8ios_baseC2Ev(void* self) {
    if (self) memset(self, 0, 32);
}

__attribute__((visibility("default")))
void _ZNSt8ios_baseD2Ev(void*) {}

__attribute__((visibility("default")))
void _ZNSt8ios_base5imbueERKSt6locale(void* ret_loc, void*, const void* loc) {
    if (ret_loc && loc) memcpy(ret_loc, loc, sizeof(void*));
}

__attribute__((visibility("default")))
void _ZNSt8ios_base16_M_throw_failureEv(void*) {}

__attribute__((visibility("default")))
void _ZNSt13_Filebuf_baseC1Ev(stl_filebuf_base* self) {
    if (!self) return;
    self->fd = -1;
    self->openmode = 0;
    self->is_open = 0;
}

__attribute__((visibility("default")))
bool _ZNSt13_Filebuf_base7_M_openEPKci(stl_filebuf_base* self, const char* path, int mode) {
    if (!self || !path) return false;
    int flags = O_RDONLY;
    if ((mode & 0x10) && (mode & 0x08)) {
        flags = O_RDWR | O_CREAT;
    } else if (mode & 0x10) {
        flags = O_WRONLY | O_CREAT | ((mode & 0x01) ? O_APPEND : O_TRUNC);
    }
    int fd = open(path, flags, 0644);
    if (fd < 0) return false;
    self->fd = fd;
    self->openmode = mode;
    self->is_open = 1;
    return true;
}

__attribute__((visibility("default")))
bool _ZNSt13_Filebuf_base8_M_closeEv(stl_filebuf_base* self) {
    if (!self) return false;
    if (self->fd >= 0) {
        close(self->fd);
        self->fd = -1;
    }
    self->is_open = 0;
    return true;
}

__attribute__((visibility("default")))
long _ZNSt13_Filebuf_base7_M_seekEli(stl_filebuf_base* self, long off, int dir) {
    if (!self || self->fd < 0) return -1;
    int whence = (dir == 1) ? SEEK_CUR : ((dir == 2) ? SEEK_END : SEEK_SET);
    return (long)lseek(self->fd, off, whence);
}

__attribute__((visibility("default")))
long _ZNSt13_Filebuf_base12_M_file_sizeEv(stl_filebuf_base* self) {
    if (!self || self->fd < 0) return 0;
    struct stat st;
    if (fstat(self->fd, &st) != 0) return 0;
    return (long)st.st_size;
}

__attribute__((visibility("default")))
int _ZNSt13_Filebuf_base8_M_writeEPci(stl_filebuf_base* self, char* buf, int n) {
    if (!self || self->fd < 0 || !buf || n <= 0) return 0;
    ssize_t w = write(self->fd, buf, (size_t)n);
    return (w < 0) ? 0 : (int)w;
}

__attribute__((visibility("default")))
void _ZNSt13_Filebuf_base8_M_unmapEPvl(stl_filebuf_base*, void* p, long len) {
    if (p && len > 0) munmap(p, (size_t)len);
}

__attribute__((visibility("default")))
int _ZNSt10_UnderflowIcSt11char_traitsIcEE7_M_doitEPSt13basic_filebufIcS1_E(void*) {
    return -1;
}

} // extern "C"
