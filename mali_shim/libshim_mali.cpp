#include <errno.h>
#include <stdint.h>
#include <sys/ioctl.h>

struct shim_ion_fd_data {
    int32_t handle;
    int32_t fd;
};

#define SHIM_ION_IOC_MAGIC 'I'
#define SHIM_ION_IOC_INVALIDATE _IOWR(SHIM_ION_IOC_MAGIC, 8, struct shim_ion_fd_data)

extern "C" int ion_invalidate_fd(int fd, int handle_fd) {
    if (fd < 0 || handle_fd < 0) {
        return -EINVAL;
    }
    struct shim_ion_fd_data data;
    data.handle = 0;
    data.fd = handle_fd;
    int ret = ioctl(fd, SHIM_ION_IOC_INVALIDATE, &data);
    if (ret < 0) {
        return -errno;
    }
    return ret;
}

namespace android {
class CallStack {
public:
    CallStack(const char* logtag, int ignoreDepth);
    ~CallStack();
};

CallStack::CallStack(const char* /*logtag*/, int /*ignoreDepth*/) {}
CallStack::~CallStack() {}
}  // namespace android
