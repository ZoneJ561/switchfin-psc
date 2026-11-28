#define _GNU_SOURCE
#include <errno.h>
#include <pthread.h>
#include <semaphore.h>
#include <stdint.h>
#include <sys/syscall.h>
#include <time.h>
#include <unistd.h>

char __libc_single_threaded = 0;

int getentropy(void* buffer, size_t length) {
    unsigned char* cursor = buffer;
    if (length > 256) { errno = EIO; return -1; }
    while (length) {
        long count = syscall(SYS_getrandom, cursor, length, 0);
        if (count < 0 && errno == EINTR) continue;
        if (count <= 0) return -1;
        cursor += count;
        length -= (size_t)count;
    }
    return 0;
}

uint32_t arc4random(void) {
    uint32_t value = 0;
    (void)getentropy(&value, sizeof value);
    return value;
}

static struct timespec realtime_deadline(clockid_t clock, const struct timespec* deadline) {
    if (clock == CLOCK_REALTIME) return *deadline;
    struct timespec from, now, result;
    clock_gettime(clock, &from);
    clock_gettime(CLOCK_REALTIME, &now);
    int64_t ns = (int64_t)(deadline->tv_sec - from.tv_sec) * 1000000000LL + deadline->tv_nsec - from.tv_nsec;
    if (ns < 0) ns = 0;
    ns += now.tv_nsec;
    result.tv_sec = now.tv_sec + (time_t)(ns / 1000000000LL);
    result.tv_nsec = (long)(ns % 1000000000LL);
    return result;
}

int pthread_cond_clockwait(pthread_cond_t* cond, pthread_mutex_t* mutex, clockid_t clock, const struct timespec* deadline) {
    struct timespec real = realtime_deadline(clock, deadline);
    return pthread_cond_timedwait(cond, mutex, &real);
}
int pthread_mutex_clocklock(pthread_mutex_t* mutex, clockid_t clock, const struct timespec* deadline) {
    struct timespec real = realtime_deadline(clock, deadline);
    return pthread_mutex_timedlock(mutex, &real);
}
int pthread_rwlock_clockrdlock(pthread_rwlock_t* lock, clockid_t clock, const struct timespec* deadline) {
    struct timespec real = realtime_deadline(clock, deadline);
    return pthread_rwlock_timedrdlock(lock, &real);
}
int pthread_rwlock_clockwrlock(pthread_rwlock_t* lock, clockid_t clock, const struct timespec* deadline) {
    struct timespec real = realtime_deadline(clock, deadline);
    return pthread_rwlock_timedwrlock(lock, &real);
}
int sem_clockwait(sem_t* sem, clockid_t clock, const struct timespec* deadline) {
    struct timespec real = realtime_deadline(clock, deadline);
    return sem_timedwait(sem, &real);
}
