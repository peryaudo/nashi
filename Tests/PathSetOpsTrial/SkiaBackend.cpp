// SPDX-License-Identifier: Apache-2.0
// Skia path operations behind trial.h. Skia has no operation that clips an open line.
#include <cstdlib>
#include <cstring>
#include <optional>
#include <vector>

#include "include/core/SkPath.h"
#include "include/core/SkPathBuilder.h"
#include "include/pathops/SkPathOps.h"
#include "trial.h"

static SkPath build(const double *d, int n, bool evenOdd) {
    SkPathBuilder b;
    b.setFillType(evenOdd ? SkPathFillType::kEvenOdd : SkPathFillType::kWinding);
    for (int i = 0; i < n;) {
        int verb = static_cast<int>(d[i++]);
        auto p = [&](int k) { return SkPoint::Make(static_cast<float>(d[i + 2 * k]), static_cast<float>(d[i + 2 * k + 1])); };
        switch (verb) {
        case 0: b.moveTo(p(0)); i += 2; break;
        case 1: b.lineTo(p(0)); i += 2; break;
        case 2: b.quadTo(p(0), p(1)); i += 4; break;
        case 3: b.cubicTo(p(0), p(1), p(2)); i += 6; break;
        default: b.close();
        }
    }
    return b.detach();
}

extern "C" int trial_op(int op, const double *a, int na, const double *b, int nb, int evenOdd,
                        double **out, int *nout) {
    if (op > 4) return 1;
    SkPath first = build(a, na, evenOdd);
    std::optional<SkPath> result;
    if (op == 4) {
        result = Simplify(first);
    } else {
        static const SkPathOp ops[] = {kUnion_SkPathOp, kIntersect_SkPathOp, kDifference_SkPathOp, kXOR_SkPathOp};
        result = Op(first, build(b, nb, evenOdd), ops[op]);
    }
    if (!result) return 2;
    // The operations answer with an even-odd path; AsWinding orients its holes.
    result = AsWinding(*result);
    if (!result) return 2;

    // The recorded convention: a contour runs against Skia's direction, and the line that
    // returns to its start is left to the close.
    struct Segment { int verb; std::vector<SkPoint> points; };
    std::vector<double> d;
    std::vector<Segment> contour;
    SkPoint start{0, 0};
    auto put = [&](int verb, const std::vector<SkPoint> &points) {
        d.push_back(verb);
        for (SkPoint point : points) {
            d.push_back(point.fX);
            d.push_back(point.fY);
        }
    };
    auto flush = [&](bool closed) {
        if (closed && !contour.empty() && contour.back().verb == 1 && contour.back().points.back() == start)
            contour.pop_back();
        // As the other candidates do, a point inside a straight run is left out.
        for (size_t i = 1; i < contour.size();) {
            SkPoint from = i > 1 ? contour[i - 2].points.back() : start, via = contour[i - 1].points.back(),
                    to = contour[i].points.back();
            SkVector u = via - from, v = to - via;
            if (contour[i - 1].verb == 1 && contour[i].verb == 1 && u.cross(v) == 0 && u.dot(v) > 0) {
                contour[i - 1].points.back() = to;
                contour.erase(contour.begin() + i);
            } else {
                ++i;
            }
        }
        put(0, {contour.empty() ? start : contour.back().points.back()});
        for (size_t i = contour.size(); i-- > 0;) {
            std::vector<SkPoint> reversed;
            for (size_t k = contour[i].points.size() - 1; k-- > 0;) reversed.push_back(contour[i].points[k]);
            reversed.push_back(i ? contour[i - 1].points.back() : start);
            put(contour[i].verb, reversed);
        }
        if (closed) put(4, {});
        contour.clear();
    };
    auto points = result->points();
    auto weights = result->conicWeights();
    size_t p = 0, w = 0;
    bool open = false;
    for (SkPathVerb verb : result->verbs()) {
        switch (verb) {
        case SkPathVerb::kMove:
            if (open) flush(false);
            start = points[p++];
            open = true;
            break;
        case SkPathVerb::kLine: contour.push_back({1, {points[p]}}); p += 1; break;
        case SkPathVerb::kQuad: contour.push_back({2, {points[p], points[p + 1]}}); p += 2; break;
        case SkPathVerb::kConic: {
            SkPoint quads[1 + 2 * 4];
            int count = SkPath::ConvertConicToQuads(points[p - 1], points[p], points[p + 1], weights[w++], quads, 2);
            for (int k = 0; k < count; ++k) contour.push_back({2, {quads[1 + 2 * k], quads[2 + 2 * k]}});
            p += 2;
            break;
        }
        case SkPathVerb::kCubic: contour.push_back({3, {points[p], points[p + 1], points[p + 2]}}); p += 3; break;
        case SkPathVerb::kClose: flush(true); open = false; break;
        }
    }
    if (open) flush(false);
    *nout = static_cast<int>(d.size());
    *out = static_cast<double *>(std::malloc(d.size() * sizeof(double) + 1));
    if (!d.empty()) std::memcpy(*out, d.data(), d.size() * sizeof(double));
    return 0;
}
