// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the tasks program of toolchain/tests/test_stdlib.py, compiled by the
// clang of the target without automatic reference counting, so that it says itself what is
// retained, released and left to a pool.
#import "Tasks.h"
#include <pthread.h>
#include <semaphore.h>
#include <stdatomic.h>
#include <stdlib.h>
#include <time.h>

Class object_getClass(id object);
const char *class_getName(Class aClass);
void *_Block_copy(const void *block);
void _Block_release(const void *block);

@interface NSObject (TKMemory)
- (instancetype)retain;
- (oneway void)release;
- (instancetype)autorelease;
- (void)dealloc;
@end

static atomic_long live;

@implementation TKTracked
- (instancetype)init {
  self = [super init];
  if (self) atomic_fetch_add(&live, 1);
  return self;
}
- (void)dealloc {
  atomic_fetch_sub(&live, 1);
  [super dealloc];
}
@end

long TKLive(void) { return atomic_load(&live); }

void TKLeaveInPool(void) { [[[TKTracked alloc] init] autorelease]; }

struct answer {
  long value;
  void (^plain)(long);
  void (^tracked)(TKTracked *);
};

static void *answer_later(void *context) {
  struct answer *answer = context;
  struct timespec pause = {0, 20 * 1000 * 1000};
  nanosleep(&pause, 0);
  if (answer->plain) {
    answer->plain(answer->value * 3);
    _Block_release(answer->plain);
  } else {
    TKTracked *made = [[TKTracked alloc] init];
    made.value = answer->value;
    answer->tracked(made);
    [made release];
    _Block_release(answer->tracked);
  }
  free(answer);
  return 0;
}

static void start(struct answer filled) {
  struct answer *answer = malloc(sizeof *answer);
  pthread_t thread;
  *answer = filled;
  if (pthread_create(&thread, 0, answer_later, answer) != 0) abort();
  pthread_detach(thread);
}

@implementation TKWorker
- (void)tripleOf:(long)value completionHandler:(void (^)(long))completionHandler {
  start((struct answer){value, _Block_copy(completionHandler), 0});
}
- (void)trackedWithValue:(long)value completionHandler:(void (^)(TKTracked *))completionHandler {
  start((struct answer){value, 0, _Block_copy(completionHandler)});
}
@end

@interface NSObject (TKSentToSwift)
- (void)squareOf:(long)value completionHandler:(void (^)(long))completionHandler;
@end

long TKCallSquare(id object, long value) {
  __block long result = -1;
  sem_t *done = malloc(sizeof *done);
  struct timespec limit;
  sem_init(done, 0, 0);
  [object squareOf:value completionHandler:^(long handed) {
    result = handed;
    sem_post(done);
  }];
  clock_gettime(CLOCK_REALTIME, &limit);
  limit.tv_sec += 5;
  if (sem_timedwait(done, &limit) != 0) return -1;  // the semaphore stays: a late handler may still post
  return result;
}

const char *TKClassName(id object) { return class_getName(object_getClass(object)); }
