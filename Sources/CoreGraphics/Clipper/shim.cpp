// SPDX-License-Identifier: Apache-2.0
#include "shim.h"

#include <cstdlib>

#include "clipper2/clipper.engine.h"

namespace {

using Clipper2Lib::Path64;
using Clipper2Lib::Paths64;
using Clipper2Lib::Point64;

NashiClipPoint plain(const Point64 &point) { return {point.x, point.y, point.z}; }

NashiClipStatus read(const NashiClipPaths &given, Paths64 &paths) {
    if (given.count > 0 && !given.lengths) return NashiClipInvalidArgument;
    const NashiClipPoint *next = given.points;
    for (size_t i = 0; i < given.count; ++i) {
        if (given.lengths[i] > 0 && !next) return NashiClipInvalidArgument;
        Path64 path;
        for (size_t j = 0; j < given.lengths[i]; ++j, ++next) {
            for (int64_t coordinate : {next->x, next->y})
                if (coordinate < -NashiClipMaximumCoordinate || coordinate > NashiClipMaximumCoordinate)
                    return NashiClipOutOfRange;
            path.emplace_back(next->x, next->y, next->tag);
        }
        paths.push_back(std::move(path));
    }
    return NashiClipDone;
}

// Whether `made` holds `paths`; if not, what was allocated is freed and `made` is left empty.
bool write(const Paths64 &paths, NashiClipPaths &made) {
    size_t total = 0;
    for (const Path64 &path : paths) total += path.size();
    if (paths.empty()) return true;
    auto *points = static_cast<NashiClipPoint *>(std::malloc((total ? total : 1) * sizeof(NashiClipPoint)));
    auto *lengths = static_cast<size_t *>(std::malloc(paths.size() * sizeof(size_t)));
    if (!points || !lengths) {
        std::free(points);
        std::free(lengths);
        return false;
    }
    NashiClipPoint *next = points;
    for (size_t i = 0; i < paths.size(); ++i) {
        lengths[i] = paths[i].size();
        for (const Point64 &point : paths[i]) *next++ = plain(point);
    }
    made = {points, lengths, paths.size()};
    return true;
}

}

NashiClipStatus nashi_clip(NashiClipOperation operation, NashiClipFillRule fillRule, bool preserveCollinear,
                           NashiClipPaths subjects, NashiClipPaths openSubjects, NashiClipPaths clips,
                           NashiClipTagger tagger, void *context, NashiClipPaths *closed, NashiClipPaths *open) {
    if (closed) *closed = {nullptr, nullptr, 0};
    if (open) *open = {nullptr, nullptr, 0};
    if (!tagger || !closed || !open) return NashiClipInvalidArgument;
    Clipper2Lib::ClipType type;
    switch (operation) {
    case NashiClipIntersection: type = Clipper2Lib::ClipType::Intersection; break;
    case NashiClipUnion: type = Clipper2Lib::ClipType::Union; break;
    case NashiClipDifference: type = Clipper2Lib::ClipType::Difference; break;
    case NashiClipSymmetricDifference: type = Clipper2Lib::ClipType::Xor; break;
    default: return NashiClipInvalidArgument;
    }
    if (fillRule != NashiClipEvenOdd && fillRule != NashiClipNonZero) return NashiClipInvalidArgument;
    const auto rule = fillRule == NashiClipEvenOdd ? Clipper2Lib::FillRule::EvenOdd : Clipper2Lib::FillRule::NonZero;
    // No exception of the engine or of the C++ library crosses into the caller.
    try {
        Paths64 subjectPaths, openPaths, clipPaths, closedAnswer, openAnswer;
        for (auto [given, paths] : {std::pair{&subjects, &subjectPaths}, {&openSubjects, &openPaths}, {&clips, &clipPaths}}) {
            NashiClipStatus status = read(*given, *paths);
            if (status != NashiClipDone) return status;
        }
        Clipper2Lib::Clipper64 clipper;
        clipper.PreserveCollinear(preserveCollinear);
        clipper.SetZCallback([tagger, context](const Point64 &firstBottom, const Point64 &firstTop,
                                               const Point64 &secondBottom, const Point64 &secondTop, Point64 &at) {
            at.z = tagger(context, plain(firstBottom), plain(firstTop), plain(secondBottom), plain(secondTop), plain(at));
        });
        clipper.AddSubject(subjectPaths);
        clipper.AddOpenSubject(openPaths);
        clipper.AddClip(clipPaths);
        if (!clipper.Execute(type, rule, closedAnswer, openAnswer) || !write(closedAnswer, *closed))
            return NashiClipFailed;
        if (!write(openAnswer, *open)) {
            nashi_clip_free(closed);
            return NashiClipFailed;
        }
    } catch (...) {
        return NashiClipFailed;
    }
    return NashiClipDone;
}

void nashi_clip_free(NashiClipPaths *paths) {
    if (!paths) return;
    std::free(const_cast<NashiClipPoint *>(paths->points));
    std::free(const_cast<size_t *>(paths->lengths));
    *paths = {nullptr, nullptr, 0};
}
