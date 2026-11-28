#pragma once

// GCC 12's libstdc++ refers to these later glibc entry points. The PSC
// client supplies compatible implementations over glibc 2.24 primitives.
#include <pthread.h>
#include <semaphore.h>
#include <time.h>

#ifdef __cplusplus
extern "C" {
#endif
int pthread_cond_clockwait(pthread_cond_t*, pthread_mutex_t*, clockid_t, const struct timespec*);
int pthread_mutex_clocklock(pthread_mutex_t*, clockid_t, const struct timespec*);
int pthread_rwlock_clockrdlock(pthread_rwlock_t*, clockid_t, const struct timespec*);
int pthread_rwlock_clockwrlock(pthread_rwlock_t*, clockid_t, const struct timespec*);
int sem_clockwait(sem_t*, clockid_t, const struct timespec*);
#ifdef __cplusplus
}
#endif
