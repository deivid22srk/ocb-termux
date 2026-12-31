/* Termux/Android shim.
 *
 * Blood's std calls copy_file_range on every Linux target, Android included,
 * but bionic only exports it from API 34. Linking for android-arm64 (API 28)
 * therefore fails with an undefined symbol. This provides the symbol on
 * Android by going straight to the kernel; if the kernel refuses, ENOSYS
 * makes Blood fall back to streaming the bytes, as it already does.
 * On glibc Linux this file is empty and libc's own copy_file_range is used.
 */
#if defined(__ANDROID__)
#include <errno.h>
#include <stddef.h>
#include <sys/syscall.h>
#include <sys/types.h>
#include <unistd.h>

#ifndef __NR_copy_file_range
#if defined(__aarch64__)
#define __NR_copy_file_range 285
#endif
#endif

ssize_t copy_file_range(int fd_in, off64_t *off_in, int fd_out,
                        off64_t *off_out, size_t len, unsigned int flags) {
#ifdef __NR_copy_file_range
    return (ssize_t)syscall(__NR_copy_file_range, fd_in, off_in, fd_out,
                            off_out, len, flags);
#else
    (void)fd_in; (void)off_in; (void)fd_out; (void)off_out; (void)len; (void)flags;
    errno = ENOSYS;
    return -1;
#endif
}
#endif
