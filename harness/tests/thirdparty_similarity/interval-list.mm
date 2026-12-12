// SPDX-License-Identifier: Apache-2.0
// Written for tools/thirdparty-similarity: the file that stands for another project's. It is
// compared, never compiled. StepForStep.swift does the same steps in Swift, OwnWay.swift the same
// job by other steps.
#import <Foundation/Foundation.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    size_t low;
    size_t high;  // not in the interval
} interval_t;

@interface IntervalList : NSObject {
    interval_t *_items;
    size_t _used;
    size_t _room;
    size_t _total;
}
- (BOOL)addFrom:(size_t)low to:(size_t)high;
- (BOOL)removeFrom:(size_t)low to:(size_t)high;
@end

@implementation IntervalList

- (BOOL)addFrom:(size_t)low to:(size_t)high
{
    if (low >= high) {
        return NO;
    }
    /* The first interval that ends at or after `low`. */
    size_t left = 0;
    size_t right = _used;
    while (left < right) {
        size_t middle = left + (right - left) / 2;
        if (_items[middle].high < low) {
            left = middle + 1;
        } else {
            right = middle;
        }
    }
    size_t first = left;
    size_t last = first;
    size_t covered = 0;
    while (last < _used && _items[last].low <= high) {
        interval_t *item = &_items[last];
        if (item->low < low) low = item->low;
        if (item->high > high) high = item->high;
        covered += item->high - item->low;
        last++;
    }
    if (last == first) {
        if (_used == _room) {
            size_t room = _room ? _room * 2 : 8;
            interval_t *grown = (interval_t *)realloc(_items, room * sizeof(interval_t));
            if (!grown) return NO;
            _items = grown;
            _room = room;
        }
        memmove(_items + first + 1, _items + first, (_used - first) * sizeof(interval_t));
        _used++;
    } else if (last - first > 1) {
        memmove(_items + first + 1, _items + last, (_used - last) * sizeof(interval_t));
        _used -= last - first - 1;
    }
    _items[first].low = low;
    _items[first].high = high;
    _total = _total + (high - low) - covered;
    return covered != high - low;
}

- (BOOL)removeFrom:(size_t)low to:(size_t)high
{
    BOOL changed = NO;
    size_t index = 0;
    while (index < _used) {
        interval_t item = _items[index];
        if (item.high <= low || item.low >= high) {
            index++;
            continue;
        }
        changed = YES;
        _items[index].high = item.low;
        if (item.low < low) {
            _items[index].high = low;
            index++;
        }
        if (item.high > high) {
            [self addFrom:high to:item.high];
            break;
        }
    }
    return changed;
}

@end
