// SPDX-License-Identifier: Apache-2.0
// The C interface of the polygon set operations of Clipper2 (ThirdParty/clipper2, ADR-0289).
#pragma once
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct NashiClipPoint {
    int64_t x, y;
    int64_t tag;
} NashiClipPoint;

// `count` paths: path i has `lengths[i]` points, which follow those of the paths before it.
typedef struct NashiClipPaths {
    const NashiClipPoint *points;
    const size_t *lengths;
    size_t count;
} NashiClipPaths;

typedef enum NashiClipOperation {
    NashiClipIntersection,
    NashiClipUnion,
    NashiClipDifference,
    NashiClipSymmetricDifference,
} NashiClipOperation;

typedef enum NashiClipFillRule { NashiClipEvenOdd, NashiClipNonZero } NashiClipFillRule;

typedef enum NashiClipStatus {
    NashiClipDone,
    // An operation or fill rule that is none of the above, a missing argument, or points or
    // lengths missing where the counts say there are some.
    NashiClipInvalidArgument,
    // A coordinate beyond plus or minus NashiClipMaximumCoordinate.
    NashiClipOutOfRange,
    // The engine reported failure or ran out of memory.
    NashiClipFailed,
} NashiClipStatus;

static const int64_t NashiClipMaximumCoordinate = INT64_MAX >> 2;

// The tag of a vertex the operation makes where the edges `first` and `second` meet. `first` is
// a subject's edge when one of the two is. `at.tag` is that of the edge's end that `at` coincides
// with, else 0. The engine may also call it where it splits a contour that crosses itself.
typedef int64_t (*NashiClipTagger)(void *context, NashiClipPoint firstBottom, NashiClipPoint firstTop,
                                   NashiClipPoint secondBottom, NashiClipPoint secondTop, NashiClipPoint at);

// Applies `operation` to the polygons `subjects` and the lines `openSubjects` on one side and
// the polygons `clips` on the other. Polygons are closed without repeating their first point.
// `closed` receives the polygons of the answer and `open` what is left of the lines; the caller
// frees both with nashi_clip_free. On another status than NashiClipDone both are empty.
NashiClipStatus nashi_clip(NashiClipOperation operation, NashiClipFillRule fillRule, bool preserveCollinear,
                           NashiClipPaths subjects, NashiClipPaths openSubjects, NashiClipPaths clips,
                           NashiClipTagger tagger, void *context, NashiClipPaths *closed, NashiClipPaths *open);

void nashi_clip_free(NashiClipPaths *paths);

#ifdef __cplusplus
}
#endif
