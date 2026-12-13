// SPDX-License-Identifier: Apache-2.0
// Reference storage and initialization. Objective-C initializers can return a shared
// object and still serve as designated initializers for subclasses (IndexPath.md, U22).

#import <Foundation/NSIndexPath.h>
#include <objc/runtime.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

extern NSIndexPath *_NashiShareIndexPath(NSIndexPath *, const NSInteger *, NSInteger);
extern NSInteger _NashiIndexPathHash(const NSInteger *, NSInteger);
extern NSString *_NashiIndexPathDescription(NSString *, const NSInteger *, NSInteger);
extern void _NashiEncodeIndexPath(NSCoder *, _Bool, const NSInteger *, NSInteger);
extern _Bool _NashiDecodeIndexPath(NSIndexPath *, NSCoder *, _Bool,
                                     void (*store)(NSIndexPath *, const NSInteger *, NSInteger));

@implementation NSIndexPath {
    NSInteger *_indexes;
    NSInteger _length;
}

- (instancetype)init {
    return [self initWithIndexes:NULL length:0];
}

- (instancetype)initWithIndex:(NSInteger)index {
    return [self initWithIndexes:&index length:1];
}

static void storeIndexes(NSIndexPath *path, const NSInteger *indexes, NSInteger length) {
    if (length < 0 || (length > 0 && indexes == NULL) ||
        (size_t)length > SIZE_MAX / sizeof(NSInteger)) {
        abort();
    }
    if (length > 0) {
        size_t size = (size_t)length * sizeof(NSInteger);
        path->_indexes = malloc(size);
        if (!path->_indexes) abort();
        memcpy(path->_indexes, indexes, size);
    }
    path->_length = length;
}

static NSIndexPath *shareBasePath(NSIndexPath *path) {
    if (object_getClass(path) != [NSIndexPath class]) return path;
    NSIndexPath *shared = _NashiShareIndexPath(path, path->_indexes, path->_length);
    if (shared != path) {
        [shared retain];
        [path release];
    }
    return shared;
}

static BOOL permitsCoding(NSIndexPath *path) {
    Class cls = object_getClass(path);
    Class base = [NSIndexPath class];
    SEL selector = @selector(supportsSecureCoding);
    return cls == base ||
        (class_getClassMethod(cls, selector) != class_getClassMethod(class_getSuperclass(cls), selector) &&
         [cls supportsSecureCoding]);
}

- (instancetype)initWithIndexes:(const NSInteger *)indexes length:(NSInteger)length {
    self = [super init];
    if (!self) return nil;
    storeIndexes(self, indexes, length);
    return shareBasePath(self);
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self && _NashiDecodeIndexPath(self, coder, permitsCoding(self), storeIndexes)) {
        return shareBasePath(self);
    }
    [self release];
    return nil;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    _NashiEncodeIndexPath(coder, permitsCoding(self), _indexes, _length);
}

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (void)dealloc {
    free(_indexes);
    [super dealloc];
}

- (NSInteger)length {
    return _length;
}

- (NSInteger)indexAtPosition:(NSInteger)position {
    return position >= 0 && position < _length ? _indexes[position] : NSNotFound;
}

- (void)getIndexes:(NSInteger *)indexes range:(NSRange)range {
    if (range.location > (NSUInteger)_length || range.length > (NSUInteger)_length - range.location) {
        abort();
    }
    if (range.length > 0) {
        memcpy(indexes, _indexes + range.location, range.length * sizeof(NSInteger));
    }
}

- (void)getIndexes:(NSInteger *)indexes {
    [self getIndexes:indexes range:(NSRange){0, self.length}];
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[NSIndexPath class]]) return NO;
    NSIndexPath *other = object;
    return _length == other->_length &&
        (_length == 0 || memcmp(_indexes, other->_indexes, (size_t)_length * sizeof(NSInteger)) == 0);
}

- (NSUInteger)hash {
    return (NSUInteger)_NashiIndexPathHash(_indexes, _length);
}

- (NSString *)description {
    return _NashiIndexPathDescription([super description], _indexes, _length);
}

- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}

@end
