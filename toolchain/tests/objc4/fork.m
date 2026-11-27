// SPDX-License-Identifier: Apache-2.0
// fork(): the runtime's locks are taken before the fork and given back after it in the parent
// and in the child, so a child forked while other threads were sending messages, retaining,
// using weak references and @synchronized can itself use the runtime; a child of a process
// with one thread can also send a class its first message.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <objc/objc-internal.h>
#include <pthread.h>
#include <sys/wait.h>
#include <unistd.h>
#include "check.h"

@interface Worker : NSObject
- (int)work:(int)n;
@end
@implementation Worker
- (int)work:(int)n { return n + 1; }
@end

@interface Fresh : NSObject
+ (int)value;
@end
@implementation Fresh
+ (void)initialize { }
+ (int)value { return 73; }
@end

@interface Late : NSObject
+ (int)value;
@end
@implementation Late
+ (int)value { return 74; }
@end

static atomic_int stop;
static char key;

static void *busy(void *arg)
{
    // Everything here takes a lock of the runtime now and then.
    long n = 0;
    while (!atomic_load(&stop)) {
        void *pool = objc_autoreleasePoolPush();
        Worker *w = [[Worker alloc] init];
        id weak = nil;
        objc_initWeak(&weak, w);
        objc_setAssociatedObject(w, &key, w, OBJC_ASSOCIATION_ASSIGN);
        @synchronized (w) { n += [w work:1]; }
        char name[32];
        snprintf(name, sizeof(name), "forkSel%ld", n % 5000);
        sel_registerName(name);
        for (int i = 0; i < 300; i++) [w retain];
        for (int i = 0; i < 300; i++) [w release];
        objc_destroyWeak(&weak);
        [w release];
        objc_autoreleasePoolPop(pool);
    }
    return NULL;
}

// What a child does with the runtime; its exit status says how far it got.
static int child_work(void)
{
    void *pool = objc_autoreleasePoolPush();
    Worker *w = [[Worker alloc] init];
    if ([w work:41] != 42) return 10;
    id weak = nil;
    objc_initWeak(&weak, w);
    if (objc_loadWeak(&weak) != w) return 11;
    objc_destroyWeak(&weak);
    @synchronized (w) { if ([w work:1] != 2) return 12; }
    objc_setAssociatedObject(w, &key, w, OBJC_ASSOCIATION_RETAIN);
    if (objc_getAssociatedObject(w, &key) != w) return 13;
    objc_setAssociatedObject(w, &key, nil, OBJC_ASSOCIATION_RETAIN);
    Class made = objc_allocateClassPair([Worker class], "MadeInChild", 0);
    if (!made) return 14;
    objc_registerClassPair(made);
    id m = [[made alloc] init];
    if ([m work:5] != 6) return 15;
    if (sel_registerName("selectorOfTheChild") == NULL) return 16;
    for (int i = 0; i < 1000; i++) [w retain];
    for (int i = 0; i < 1000; i++) [w release];
    [m release];
    [w release];
    objc_autoreleasePoolPop(pool);
    return 0;
}

static int fork_and_wait(int (*work)(void))
{
    fflush(stdout);
    fflush(stderr);
    pid_t pid = fork();
    if (pid < 0) return -1;
    if (pid == 0) {
        alarm(20);  // a child stuck on a lock ends by signal, which the parent sees
        _exit(work());
    }
    int status = 0;
    if (waitpid(pid, &status, 0) != pid) return -2;
    if (!WIFEXITED(status)) return -100 - (WIFSIGNALED(status) ? WTERMSIG(status) : 0);
    return WEXITSTATUS(status);
}

static int first_message_in_child(void) { return [Fresh value] == 73 ? 0 : 20; }
static int late_in_child(void) { return [Late value] == 74 ? 0 : 21; }

int main(void)
{
    // One thread: a child may initialize a class.
    CHECK(fork_and_wait(first_message_in_child) == 0);
    CHECK(fork_and_wait(child_work) == 0);

    // Many threads, forked at arbitrary moments.
    enum { THREADS = 6, FORKS = 40 };
    pthread_t threads[THREADS];
    for (int i = 0; i < THREADS; i++) pthread_create(&threads[i], NULL, busy, NULL);
    int failures = 0;
    for (int i = 0; i < FORKS; i++) {
        int status = fork_and_wait(child_work);
        if (status != 0) {
            failures++;
            fprintf(stderr, "fork %d: the child ended with %d\n", i, status);
            break;  // one is enough, and a stuck child takes long
        }
        usleep(1000 * (i % 7));
    }
    CHECK(failures == 0);
    // A class without +initialize of its own is safe to use first in such a child.
    CHECK(fork_and_wait(late_in_child) == 0);
    atomic_store(&stop, 1);
    for (int i = 0; i < THREADS; i++) pthread_join(threads[i], NULL);

    // The parent is as it was.
    CHECK(child_work() == 0);
    return done("fork");
}
