// SPDX-License-Identifier: Apache-2.0
// NSCache (https://developer.apple.com/documentation/foundation/nscache), from the pages of the
// class and its delegate and the answers of the oracle (docs/spec/Foundation/NSCacheLimits.md,
// whose items the comments name).
//
// The entries are kept in the order they were last used. An entry leaves the cache, and the lock,
// before the delegate hears of it. The delegate may not use the objects of the cache that tells
// it: reading one ended the simulator's process.

#import <Foundation/NSCache.h>
#import "../Bridge/Collections.h"
#import "../Root/NashiUnimplemented.h"
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

// An entry is its own key in the dictionary, with the hash its key had when it was set, so it
// can be removed after the key has changed (U7). A sought entry stands for a key looked up.
@interface _NashiCacheEntry : NSObject {
  @public
    id _key;
    id _object;
    NSUInteger _hash, _cost;
    BOOL _sought;
    _NashiCacheEntry *_older, *_newer;
}
@end

@implementation _NashiCacheEntry
- (NSUInteger)hash {
    return _hash;
}

- (BOOL)isEqual:(id)other {
    if (other == self) {
        return YES;
    }
    _NashiCacheEntry *entry = other;
    return (_sought || entry->_sought) && _hash == entry->_hash && [_key isEqual:entry->_key];
}

- (void)dealloc {
    [_key release];
    [_object release];
    [super dealloc];
}
@end

// The caches whose delegate this thread is calling, innermost first.
struct Telling {
    const NSCache *cache;
    struct Telling *outer;
};
static __thread struct Telling *telling;

static void requireUntold(const NSCache *cache) {
    for (struct Telling *frame = telling; frame; frame = frame->outer) {
        if (frame->cache == cache) {
            fprintf(stderr, "NSCache: its delegate used the objects of the cache in cache(_:willEvictObject:)\n");
            abort();
        }
    }
}

@implementation NSCache {
    pthread_mutex_t _lock;
    // Owns the entries; the list through them, from the least recently used, does not.
    NSMutableDictionary *_entries;
    _NashiCacheEntry *_oldest, *_newest;
    // 128 bits hold the sum of any number of costs.
    unsigned __int128 _totalCost;
    NSUInteger _count;
    NSString *_name;
    id<NSCacheDelegate> _delegate;
    NSInteger _totalCostLimit, _countLimit;
}

@synthesize delegate = _delegate;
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

// The delegate hears of each object the cache still holds (U5).
- (void)dealloc {
    [self removeAllObjects];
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

// Adds the entry as the most recently used. The caller holds the lock.
static void append(NSCache *cache, _NashiCacheEntry *entry) {
    entry->_older = cache->_newest;
    if (cache->_newest) {
        cache->_newest->_newer = entry;
    } else {
        cache->_oldest = entry;
    }
    cache->_newest = entry;
}

static void removeFromList(NSCache *cache, _NashiCacheEntry *entry) {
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
}

// The entry of an equal key, or nil. The caller holds the lock.
static _NashiCacheEntry *find(NSCache *cache, id key) {
    _NashiCacheEntry *sought = [[_NashiCacheEntry alloc] init];
    sought->_sought = YES;
    sought->_key = [key retain];
    sought->_hash = [key hash];
    _NashiCacheEntry *entry = [cache->_entries objectForKey:sought];
    [sought release];
    return entry;
}

// Takes the entry out of the cache; the caller, who holds the lock, owns it.
static _NashiCacheEntry *detach(NSCache *cache, _NashiCacheEntry *entry) {
    [entry retain];
    removeFromList(cache, entry);
    cache->_totalCost -= entry->_cost;
    cache->_count--;
    [cache->_entries removeObjectForKey:entry];
    return entry;
}

// Tells the delegate of a detached entry and gives it up. Called without the lock.
static void evict(NSCache *cache, _NashiCacheEntry *entry) {
    if (!entry) {
        return;
    }
    id<NSCacheDelegate> delegate = cache->_delegate;
    if ([delegate respondsToSelector:@selector(cache:willEvictObject:)]) {
        struct Telling frame = {cache, telling};
        telling = &frame;
        [delegate cache:cache willEvictObject:entry->_object];
        telling = frame.outer;
    }
    [entry release];
}

// A limit that is not positive limits nothing (U2).
static BOOL passesALimit(NSCache *cache) {
    return (cache->_countLimit > 0 && cache->_count > (NSUInteger)cache->_countLimit) ||
           (cache->_totalCostLimit > 0 && cache->_totalCost > (unsigned __int128)cache->_totalCostLimit);
}

// Evicts the least recently used entries until the limits hold.
static void trim(NSCache *cache) {
    for (;;) {
        pthread_mutex_lock(&cache->_lock);
        _NashiCacheEntry *victim = cache->_oldest && passesALimit(cache) ? detach(cache, cache->_oldest) : nil;
        pthread_mutex_unlock(&cache->_lock);
        if (!victim) {
            return;
        }
        evict(cache, victim);
    }
}

- (NSInteger)countLimit {
    return _countLimit;
}

- (void)setCountLimit:(NSInteger)limit {
    requireUntold(self);
    pthread_mutex_lock(&_lock);
    // -1 reads back as 4294967295 (U2).
    _countLimit = limit < 0 ? (NSInteger)(uint32_t)limit : limit;
    pthread_mutex_unlock(&_lock);
    trim(self);
}

- (NSInteger)totalCostLimit {
    return _totalCostLimit;
}

- (void)setTotalCostLimit:(NSInteger)limit {
    requireUntold(self);
    pthread_mutex_lock(&_lock);
    _totalCostLimit = limit;
    pthread_mutex_unlock(&_lock);
    trim(self);
}

- (id)objectForKey:(id)key {
    requireUntold(self);
    pthread_mutex_lock(&_lock);
    _NashiCacheEntry *entry = find(self, key);
    id object = nil;
    if (entry) {
        object = [[entry->_object retain] autorelease];
        removeFromList(self, entry);
        append(self, entry);
    }
    pthread_mutex_unlock(&_lock);
    return object;
}

- (void)setObject:(id)obj forKey:(id)key {
    [self setObject:obj forKey:key cost:0];
}

- (void)setObject:(id)obj forKey:(id)key cost:(NSInteger)g {
    requireUntold(self);
    _NashiCacheEntry *entry = [[_NashiCacheEntry alloc] init];
    entry->_key = [key retain];
    entry->_hash = [key hash];
    entry->_object = [obj retain];
    // A negative cost, read as unsigned, passes every total limit (U2).
    entry->_cost = (NSUInteger)g;

    pthread_mutex_lock(&_lock);
    _NashiCacheEntry *old = find(self, key);
    if (old) {
        detach(self, old);
    }
    _NashiDictionarySetRetainingKey(_entries, entry, entry);
    append(self, entry);
    _totalCost += entry->_cost;
    _count++;
    pthread_mutex_unlock(&_lock);
    [entry release];
    // The object a key held is not evicted when it is set again (U5).
    if (old && old->_object == obj) {
        [old release];
    } else {
        evict(self, old);
    }
    trim(self);
}

- (void)removeObjectForKey:(id)key {
    requireUntold(self);
    pthread_mutex_lock(&_lock);
    _NashiCacheEntry *entry = find(self, key);
    if (entry) {
        detach(self, entry);
    }
    pthread_mutex_unlock(&_lock);
    evict(self, entry);
}

- (void)removeAllObjects {
    requireUntold(self);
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
