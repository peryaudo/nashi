// SPDX-License-Identifier: Apache-2.0
// Clipper2 on flattened curves. Each edge of an answer is matched to the input segment it lies
// on, runs of edges on one segment are replaced by that part of the segment, and the points where
// two segments meet are refined by Newton's method.
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <utility>
#include <vector>

#include "clipper2/clipper.h"
#include "trial.h"

using namespace Clipper2Lib;

struct Vec { double x, y; };
static Vec operator+(Vec a, Vec b) { return {a.x + b.x, a.y + b.y}; }
static Vec operator-(Vec a, Vec b) { return {a.x - b.x, a.y - b.y}; }
static Vec operator*(Vec a, double s) { return {a.x * s, a.y * s}; }
static double length(Vec a) { return std::hypot(a.x, a.y); }
static Vec lerp(Vec a, Vec b, double t) { return a * (1 - t) + b * t; }

struct Curve {
    std::vector<Vec> c;  // 2 to 4 control points
    std::vector<Vec> flat;
    Vec at(double t) const {
        std::vector<Vec> p = c;
        for (size_t n = p.size() - 1; n > 0; --n)
            for (size_t i = 0; i < n; ++i) p[i] = lerp(p[i], p[i + 1], t);
        return p[0];
    }
    std::vector<Vec> part(double t0, double t1) const {
        auto split = [](std::vector<Vec> p, double t, bool left) {
            std::vector<Vec> l, r(p.size());
            for (size_t n = p.size(); n > 0; --n) {
                l.push_back(p[0]);
                r[n - 1] = p[n - 1];
                for (size_t i = 0; i + 1 < n; ++i) p[i] = lerp(p[i], p[i + 1], t);
            }
            return left ? l : r;
        };
        bool reverse = t0 > t1;
        if (reverse) std::swap(t0, t1);
        std::vector<Vec> p = t1 < 1 ? split(c, t1, true) : c;
        if (t0 > 0) p = split(p, t0 / t1, false);
        if (reverse) std::reverse(p.begin(), p.end());
        return p;
    }
    // The distance of q from the segment's chords and the parameter of the nearest point.
    double nearest(Vec q, double &t) const {
        double best = 1e300;
        size_t n = flat.size() - 1;
        for (size_t i = 0; i < n; ++i) {
            Vec d = flat[i + 1] - flat[i];
            double l2 = d.x * d.x + d.y * d.y;
            double u = l2 > 0 ? std::clamp(((q.x - flat[i].x) * d.x + (q.y - flat[i].y) * d.y) / l2, 0.0, 1.0) : 0;
            double dist = length(q - (flat[i] + d * u));
            if (dist < best) {
                best = dist;
                t = (i + u) / n;
            }
        }
        return best;
    }
};

static int steps(const std::vector<Vec> &c, double tolerance) {
    if (c.size() == 2) return 1;
    double m = 0;
    for (size_t i = 0; i + 2 < c.size(); ++i) m = std::max(m, length(c[i] - c[i + 1] * 2 + c[i + 2]));
    return std::clamp(static_cast<int>(std::ceil(std::sqrt(0.75 * m / tolerance))), 1, 4096);
}

struct Subpath { std::vector<Curve> curves; };

static std::vector<Subpath> parse(const double *d, int n) {
    std::vector<Subpath> subpaths;
    Vec current{0, 0}, start{0, 0};
    for (int i = 0; i < n;) {
        int verb = static_cast<int>(d[i++]);
        if (verb == 0) {
            current = start = {d[i], d[i + 1]};
            i += 2;
            subpaths.push_back({});
        } else if (verb == 4) {
            if (!subpaths.empty() && length(current - start) > 0) subpaths.back().curves.push_back({{current, start}, {}});
            current = start;
        } else {
            Curve curve;
            curve.c.push_back(current);
            for (int k = 0; k < verb; ++k, i += 2) curve.c.push_back({d[i], d[i + 1]});
            current = curve.c.back();
            if (!subpaths.empty()) subpaths.back().curves.push_back(curve);
        }
    }
    return subpaths;
}

struct Restorer {
    std::vector<const Curve *> curves;
    double near;

    // The segment both ends and the middle of an edge lie on.
    const Curve *owner(Vec p, Vec q, double &tp, double &tq) const {
        const Curve *best = nullptr;
        double error = near;
        for (const Curve *c : curves) {
            double a = 0, b = 0, m = 0;
            double e = std::max({c->nearest(p, a), c->nearest(q, b), c->nearest(lerp(p, q, 0.5), m)});
            if (e < error && std::fabs(a - b) < 0.5) {
                error = e;
                best = c;
                tp = a;
                tq = b;
            }
        }
        return best;
    }

    static void newton(const Curve &a, double &s, const Curve &b, double &t) {
        for (int i = 0; i < 20; ++i) {
            Vec f = a.at(s) - b.at(t);
            double h = 1e-7;
            Vec da = (a.at(s + h) - a.at(s - h)) * (0.5 / h), db = (b.at(t + h) - b.at(t - h)) * (0.5 / h);
            double det = da.y * db.x - da.x * db.y;
            if (std::fabs(det) < 1e-9 * (length(da) * length(db) + 1e-300)) return;
            double ds = (f.x * db.y - f.y * db.x) / det, dt = (da.y * f.x - da.x * f.y) / det;
            if (std::fabs(ds) > 0.1 || std::fabs(dt) > 0.1) return;
            s += ds;
            t += dt;
        }
    }

    void emit(const std::vector<Vec> &ring, bool closed, std::vector<double> &out) const {
        struct Run { const Curve *c; double t0, t1; Vec p, q; };
        std::vector<Run> runs;
        size_t n = ring.size(), edges = closed ? n : n - 1;
        for (size_t i = 0; i < edges; ++i) {
            Vec p = ring[i], q = ring[(i + 1) % n];
            double tp = 0, tq = 1;
            const Curve *c = owner(p, q, tp, tq);
            if (c && !runs.empty() && runs.back().c == c && (tq - tp) * (runs.back().t1 - runs.back().t0) > 0 &&
                std::fabs(tp - runs.back().t1) < 1e-3) {
                runs.back().t1 = tq;
                runs.back().q = q;
            } else {
                runs.push_back({c, tp, tq, p, q});
            }
        }
        if (runs.empty()) return;
        if (closed && runs.size() > 1 && runs.back().c && runs.back().c == runs.front().c &&
            std::fabs(runs.back().t1 - runs.front().t0) < 1e-3) {
            runs.front().t0 = runs.back().t0;
            runs.front().p = runs.back().p;
            runs.pop_back();
        }
        size_t count = runs.size();
        for (size_t i = 0; i < count; ++i) {
            if (!closed && i + 1 == count) break;
            Run &a = runs[i], &b = runs[(i + 1) % count];
            if (!a.c || !b.c || a.c == b.c) continue;
            double s = a.t1, t = b.t0;
            newton(*a.c, s, *b.c, t);
            if (s >= -1e-9 && s <= 1 + 1e-9 && t >= -1e-9 && t <= 1 + 1e-9) {
                a.t1 = std::clamp(s, 0.0, 1.0);
                b.t0 = std::clamp(t, 0.0, 1.0);
            }
        }
        for (Run &r : runs) {
            for (double *t : {&r.t0, &r.t1}) {
                if (*t < 1e-6) *t = 0;
                if (*t > 1 - 1e-6) *t = 1;
            }
        }
        auto pieceOf = [](const Run &r) { return r.c ? r.c->part(r.t0, r.t1) : std::vector<Vec>{r.p, r.q}; };
        Vec start = pieceOf(runs[0]).front();
        out.insert(out.end(), {0, start.x, start.y});
        for (size_t i = 0; i < count; ++i) {
            std::vector<Vec> piece = pieceOf(runs[i]);
            if (closed && i + 1 == count && piece.size() == 2) break;
            out.push_back(static_cast<double>(piece.size() - 1));
            for (size_t k = 1; k < piece.size(); ++k) out.insert(out.end(), {piece[k].x, piece[k].y});
        }
        if (closed) out.push_back(4);
    }
};

extern "C" int trial_op(int op, const double *a, int na, const double *b, int nb, int evenOdd,
                        double **out, int *nout) {
    double extent = 0;
    for (auto [d, n] : {std::pair{a, na}, std::pair{b, nb}}) {
        for (int i = 0; i < n;) {
            int verb = static_cast<int>(d[i++]);
            for (int k = 0; k < 2 * (verb == 4 ? 0 : verb < 2 ? 1 : verb); ++k, ++i) {
                if (!std::isfinite(d[i])) return 2;
                extent = std::max(extent, std::fabs(d[i]));
            }
        }
    }
    if (extent == 0) extent = 1;
    // Integer coordinates of up to 2^49.
    double scale = std::ldexp(1.0, 48 - std::ilogb(extent));
    double tolerance = extent * 1e-6;

    std::vector<Subpath> first = parse(a, na), second = parse(b, nb);
    Restorer restorer;
    restorer.near = tolerance * 2;
    auto integer = [&](Vec p) { return Point64(std::llround(p.x * scale), std::llround(p.y * scale)); };
    auto flatten = [&](std::vector<Subpath> &subpaths) {
        Paths64 paths;
        for (Subpath &s : subpaths) {
            Path64 path;
            for (Curve &c : s.curves) {
                int count = steps(c.c, tolerance);
                c.flat.clear();
                for (int i = 0; i <= count; ++i) c.flat.push_back(c.at(static_cast<double>(i) / count));
                if (path.empty()) path.push_back(integer(c.flat.front()));
                for (int i = 1; i <= count; ++i) path.push_back(integer(c.flat[i]));
                restorer.curves.push_back(&c);
            }
            if (!path.empty()) paths.push_back(path);
        }
        return paths;
    };
    Paths64 subject = flatten(first), clip = flatten(second), closed, open;
    FillRule rule = evenOdd ? FillRule::EvenOdd : FillRule::NonZero;
    Clipper64 clipper;
    clipper.PreserveCollinear(false);
    bool lines = op >= 5;
    if (lines) clipper.AddOpenSubject(subject);
    else clipper.AddSubject(subject);
    clipper.AddClip(clip);
    static const ClipType types[] = {ClipType::Union, ClipType::Intersection, ClipType::Difference,
                                     ClipType::Xor, ClipType::Union, ClipType::Intersection, ClipType::Difference};
    if (!clipper.Execute(types[op], rule, closed, open)) return 2;

    std::vector<double> d;
    auto points = [&](const Path64 &path) {
        std::vector<Vec> ring;
        for (const Point64 &p : path) ring.push_back({p.x / scale, p.y / scale});
        return ring;
    };
    for (const Path64 &path : lines ? open : closed) restorer.emit(points(path), !lines, d);
    *nout = static_cast<int>(d.size());
    *out = static_cast<double *>(std::malloc(d.size() * sizeof(double) + 1));
    if (!d.empty()) std::memcpy(*out, d.data(), d.size() * sizeof(double));
    return 0;
}
