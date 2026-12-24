// SPDX-License-Identifier: Apache-2.0
// NSCache (https://developer.apple.com/documentation/foundation/nscache), from the pages of the
// class and its delegate (docs/spec/Foundation/NSCacheLimits.md).
//
// The entries are kept in the order they were set. An entry leaves the cache, and the lock,
// before the delegate hears of it or an object is released, so either may use the cache again.

#import <Foundation/NSCache.h>
#import "../Bridge/Collections.h"
#import "../Root/NashiUnimplemented.h"
#include <pthread.h>
#include <stdlib.h>

@interface _NashiCacheEntry : NSObject {
  @public
    id _key;
    id _object;
    NSInteger _cost;
    _NashiCacheEntry *_older, *_newer;
}
@end

@implementation _NashiCacheEntry
- (void)dealloc {
    [_key release];
    [_object release];
    [super dealloc];
}
@end

@implementation NSCache {
    pthread_mutex_t _lock;
    // Owns the entries; the list through them does not.
    NSMutableDictionary *_entries;
    _NashiCacheEntry *_oldest, *_newest;
    // The costs are not negative, and 128 bits hold the sum of any number of them.
    unsigned __int128 _totalCost;
    NSUInteger _count;
    NSString *_name;
    id<NSCacheDelegate> _delegate;
    NSInteger _totalCostLimit, _countLimit;
}

@synthesize delegate = _delegate;
@synthesize totalCostLimit = _totalCostLimit;
@synthesize countLimit = _countLimit;

- (instancetype)init {
    self = [super init];
    if (self) {
        pthread_mutexattr_t attributes;
        if (pthread_mutexattr_init(&attributes) != 0 ||
            pthread_mutexattr_settype(&attributes, PTHREAD_MUTEX_RECURSIVE) != 0 ||
            pthread_mutex_init(&_lock, &attributes) != 0) {
            abort();
        }
        pthread_mutexattr_destroy(&attributes);
        _entries = [[NSMutableDictionary alloc] init];
        _name = [[NSString alloc] init];
    }
    return self;
}

- (void)dealloc {
    [_entries release];
    [_name release];
    pthread_mutex_destroy(&_lock);
    [super dealloc];
}

- (NSString *)name {
    pthread_mutex_lock(&_lock);
    NSString *name = [[_name retain] autorelease];
    pthread_mutex_unlock(&_lock);
    return name;
}

- (void)setName:(NSString *)name {
    NSString *copy = [name copy];
    pthread_mutex_lock(&_lock);
    NSString *old = _name;
    _name = copy;
    pthread_mutex_unlock(&_lock);
    [old release];
}

- (BOOL)evictsObjectsWithDiscardedContent {
    NASHI_UNIMPLEMENTED("NSCache.evictsObjectsWithDiscardedContent");
}

- (void)setEvictsObjectsWithDiscardedContent:(BOOL)evicts {
    NASHI_UNIMPLEMENTED("NSCache.evictsObjectsWithDiscardedContent");
}

// Takes the entry out of the cache; the caller, who holds the lock, owns it.
static _NashiCacheEntry *detach(NSCache *cache, _NashiCacheEntry *entry) {
    [entry retain];
    if (entry->_older) {
        entry->_older->_newer = entry->_newer;
    } else {
        cache->_oldest = entry->_newer;
    }
    if (entry->_newer) {
        entry->_newer->_older = entry->_older;
    } else {
        cache->_newest = entry->_older;
    }
    entry->_older = entry->_newer = nil;
    cache->_totalCost -= (unsigned __int128)entry->_cost;
    cache->_count--;
    [cache->_entries removeObjectForKey:entry->_key];
    return entry;
}

// Tells the delegate of a detached entry and gives it up. Called without the lock.
static void evict(NSCache *cache, _NashiCacheEntry *entry) {
    if (!entry) {
        return;
    }
    id<NSCacheDelegate> delegate = cache->_delegate;
    if ([delegate respondsToSelector:@selector(cache:willEvictObject:)]) {
        [delegate cache:cache willEvictObject:entry->_object];
    }
    [entry release];
}

// A limit that is not positive limits nothing.
static BOOL passesALimit(NSCache *cache) {
    return (cache->_countLimit > 0 && cache->_count > (NSUInteger)cache->_countLimit) ||
           (cache->_totalCostLimit > 0 && cache->_totalCost > (unsigned __int128)cache->_totalCostLimit);
}

- (id)objectForKey:(id)key {
    pthread_mutex_lock(&_lock);
    _NashiCacheEntry *entry = [_entries objectForKey:key];
    id object = entry ? [[entry->_object retain] autorelease] : nil;
    pthread_mutex_unlock(&_lock);
    return object;
}

- (void)setObject:(id)obj forKey:(id)key {
    [self setObject:obj forKey:key cost:0];
}

- (void)setObject:(id)obj forKey:(id)key cost:(NSInteger)g {
    _NashiCacheEntry *entry = [[_NashiCacheEntry alloc] init];
    entry->_key = [key retain];
    entry->_object = [obj retain];
    entry->_cost = g > 0 ? g : 0;

    pthread_mutex_lock(&_lock);
    _NashiCacheEntry *old = [_entries objectForKey:key];
    if (old) {
        detach(self, old);
    }
    _NashiDictionarySetRetainingKey(_entries, key, entry);
    entry->_older = _newest;
    if (_newest) {
        _newest->_newer = entry;
    } else {
        _oldest = entry;
    }
    _newest = entry;
    _totalCost += (unsigned __int128)entry->_cost;
    _count++;
    pthread_mutex_unlock(&_lock);
    [entry release];
    evict(self, old);

    for (;;) {
        pthread_mutex_lock(&_lock);
        _NashiCacheEntry *victim = _oldest && passesALimit(self) ? detach(self, _oldest) : nil;
        pthread_mutex_unlock(&_lock);
        if (!victim) {
            return;
        }
        evict(self, victim);
    }
}

- (void)removeObjectForKey:(id)key {
    pthread_mutex_lock(&_lock);
    _NashiCacheEntry *entry = [_entries objectForKey:key];
    if (entry) {
        detach(self, entry);
    }
    pthread_mutex_unlock(&_lock);
    evict(self, entry);
}

- (void)removeAllObjects {
    // What the delegate sets meanwhile stays.
    pthread_mutex_lock(&_lock);
    NSUInteger count = _count;
    _NashiCacheEntry **removed = count ? calloc(count, sizeof *removed) : NULL;
    if (count && !removed) {
        abort();
    }
    for (NSUInteger index = 0; index < count; index++) {
        removed[index] = detach(self, _oldest);
    }
    pthread_mutex_unlock(&_lock);
    for (NSUInteger index = 0; index < count; index++) {
        evict(self, removed[index]);
    }
    free(removed);
}

@end
