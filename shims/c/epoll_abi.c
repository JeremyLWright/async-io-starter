/*
 * epoll_abi.c — required ABI shim for environment validation (Lab00).
 *
 * Prints the C compiler's view of `struct epoll_event` on the running
 * architecture so the managed `EpollEvent` struct can be checked against it.
 *
 * Expected on arm64 (aarch64):  sizeof=16 offsetof_events=0 offsetof_data=8
 * Expected on x86-64 (packed):  sizeof=12 offsetof_events=0 offsetof_data=4
 *
 * Any `sizeof=12` output means you are not running natively on arm64.
 * Build inside the course container:  gcc -O2 -o epoll_abi shims/c/epoll_abi.c
 */
#include <stdio.h>
#include <stddef.h>
#include <stdint.h>
#include <limits.h>
#include <unistd.h>
#include <pthread.h>
#include <sys/epoll.h>
#include <sys/utsname.h>

int main(void) {
    struct utsname u;
    uname(&u);
    printf("machine=%s\n", u.machine);
    printf("sizeof=%zu offsetof_events=%zu offsetof_data=%zu\n",
           sizeof(struct epoll_event),
           offsetof(struct epoll_event, events),
           offsetof(struct epoll_event, data));
    printf("EPOLLIN=0x%x EPOLLOUT=0x%x EPOLLERR=0x%x EPOLLHUP=0x%x EPOLLRDHUP=0x%x "
           "EPOLLONESHOT=0x%x EPOLLET=0x%x\n",
           (unsigned)EPOLLIN, (unsigned)EPOLLOUT, (unsigned)EPOLLERR, (unsigned)EPOLLHUP,
           (unsigned)EPOLLRDHUP, (unsigned)EPOLLONESHOT, (unsigned)EPOLLET);
    printf("sizeof_size_t=%zu sizeof_ssize_t=%zu sizeof_long=%zu\n",
           sizeof(size_t), sizeof(ssize_t), sizeof(long));
    printf("pagesize=%ld\n", sysconf(_SC_PAGESIZE));

    /* Default pthread stack size as libc reports it (musl vs glibc differ). */
    pthread_attr_t a;
    size_t stack = 0, guard = 0;
    if (pthread_attr_init(&a) == 0) {
        pthread_attr_getstacksize(&a, &stack);
        pthread_attr_getguardsize(&a, &guard);
        pthread_attr_destroy(&a);
    }
    printf("libc_default_thread_stack=%zu guard=%zu\n", stack, guard);
    return 0;
}
