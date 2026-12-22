// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Glibc

var checks = 0
func check(_ condition: Bool, _ name: String) {
    checks += 1
    if !condition { print("failed: \(name)") }
}
func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
func line(_ points: [CGPoint], closed: Bool = false) -> PathCore {
    PathCore(elements: [.move(points[0])] + points.dropFirst().map { .line($0) } + (closed ? [.close] : []))
}
func inside(_ path: PathCore, _ x: CGFloat, _ y: CGFloat) -> Bool {
    path.contains(p(x, y), rule: .winding)
}

let segment = line([p(0, 0), p(10, 0)])
if CommandLine.arguments.count > 1 {
    let argument = CommandLine.arguments[1]
    switch argument {
    case "negative-width", "nan-width", "infinite-width":
        let width: CGFloat = argument == "negative-width" ? -1 : (argument == "nan-width" ? .nan : .infinity)
        _ = segment.stroked(width: width, cap: .butt, join: .miter, miterLimit: 10)
    case "nan-limit", "infinite-limit":
        _ = segment.stroked(width: 2, cap: .butt, join: .miter, miterLimit: argument == "nan-limit" ? .nan : .infinity)
    case "fine-dash":
        _ = segment.dashed(lengths: [1, 1e-20], phase: 0)
    case "nan-phase", "infinite-phase":
        _ = segment.dashed(lengths: [2, 2], phase: argument == "nan-phase" ? .nan : .infinity)
    case "negative-dash", "nan-dash", "infinite-dash", "zero-period", "overflow-period":
        let lengths: [CGFloat]
        switch argument {
        case "negative-dash": lengths = [2, -1]
        case "nan-dash": lengths = [2, .nan]
        case "infinite-dash": lengths = [2, .infinity]
        case "zero-period": lengths = [0, 0]
        default: lengths = [.greatestFiniteMagnitude, .greatestFiniteMagnitude]
        }
        _ = segment.dashed(lengths: lengths, phase: 0)
    case "zero-tolerance", "negative-tolerance", "nan-tolerance", "infinite-tolerance":
        let tolerance: CGFloat
        switch argument {
        case "zero-tolerance": tolerance = 0
        case "negative-tolerance": tolerance = -1
        case "nan-tolerance": tolerance = .nan
        default: tolerance = .infinity
        }
        _ = segment.stroked(width: 2, cap: .butt, join: .miter, miterLimit: 10, tolerance: tolerance)
    default: break
    }
    exit(0)
}
for cap in [CGLineCap.butt, .round, .square] {
    let outline = segment.stroked(width: 4, cap: cap, join: .miter, miterLimit: 10)
    let extensionLength: CGFloat = cap == .butt ? 0 : 2
    check(outline.curveBounds == CGRect(x: -extensionLength, y: -2, width: 10 + 2 * extensionLength, height: 4),
          "segment bounds \(cap)")
    check(inside(outline, 5, 1) && !inside(outline, 5, 3), "segment half width")
    check(inside(outline, -1, 0) == (cap != .butt), "start cap")
    check(inside(outline, 11, 0) == (cap != .butt), "end cap")
    check(inside(outline, 11.6, 1.6) == (cap == .square), "cap corner")
}
let slanted = line([p(0, 0), p(3, 4)])
let slantedSquare = slanted.stroked(width: 4, cap: .square, join: .miter, miterLimit: 10)
check(inside(slantedSquare, 4.8, 4.5) && !inside(slantedSquare, 5.8, 4.5), "slanted cap follows tangent")
let corner = line([p(0, 0), p(10, 0), p(10, 10)])
for join in [CGLineJoin.miter, .round, .bevel] {
    let outline = corner.stroked(width: 4, cap: .butt, join: join, miterLimit: 2)
    // Outer offsets of the right-angle corner are (10,-2) and
    // (12,0). Miter reaches (12,-2), round radius 2, bevel x-y=12.
    check(inside(outline, 10.5, -0.5), "all joins contain near corner")
    check(inside(outline, 11.3, -1.3) == (join != .bevel), "round and miter")
    check(inside(outline, 11.8, -1.8) == (join == .miter), "miter tip")
    check(!inside(outline, 12.1, -1.8), "outside corner")
}
for limit in [CGFloat(1), 1.5] {
    let outline = corner.stroked(width: 4, cap: .butt, join: .miter, miterLimit: limit)
    check(inside(outline, 11.8, -1.8) == (limit > 1), "miter limit compared with sqrt(2)")
}
let apex = line([p(-4, -3), p(0, 0), p(4, -3)])
check(inside(apex.stroked(width: 4, cap: .butt, join: .miter, miterLimit: 1.25), 0, 2.2), "miter at exact ratio")
check(!inside(apex.stroked(width: 4, cap: .butt, join: .miter, miterLimit: 1.24), 0, 2.2), "bevel below exact ratio")
let square = PathCore.rectangle(CGRect(x: 0, y: 0, width: 10, height: 10))
let ring = square.stroked(width: 4, cap: .butt, join: .miter, miterLimit: 10)
check(ring.curveBounds == CGRect(x: -2, y: -2, width: 14, height: 14), "closed bounds")
check(inside(ring, -1.5, -1.5) && inside(ring, 9, 5) && !inside(ring, 5, 5), "closed seam and hole")
let reversed = line([p(0, 0), p(0, 10), p(10, 10), p(10, 0)], closed: true)
let reverseRing = reversed.stroked(width: 4, cap: .square, join: .miter, miterLimit: 10)
check(inside(reverseRing, -1.5, -1.5) && !inside(reverseRing, 5, 5), "reverse winding")
let backtrack = line([p(0, 0), p(10, 0), p(0, 0)])
check(inside(backtrack.stroked(width: 4, cap: .butt, join: .round, miterLimit: 10), 11, 0), "round reversal")
check(!inside(backtrack.stroked(width: 4, cap: .butt, join: .miter, miterLimit: 10), 11, 0), "miter reversal")
check(inside(backtrack.stroked(width: 4, cap: .butt, join: .bevel, miterLimit: 10), 5, 1), "overlapping opposed segments")
check(segment.stroked(width: 0, cap: .round, join: .round, miterLimit: 10).elements.isEmpty, "zero width")

let point = line([p(0, 0), p(0, 0)])
check(point.stroked(width: 4, cap: .butt, join: .miter, miterLimit: 10).elements.isEmpty, "equal-point butt")
check(inside(point.stroked(width: 4, cap: .round, join: .miter, miterLimit: 10), 1.9, 0), "equal-point round")
check(inside(point.stroked(width: 4, cap: .square, join: .miter, miterLimit: 10), 2.5, 0), "equal-point square")
check(point.dashed(lengths: [3, 2], phase: 0).elements.isEmpty, "zero-length line has no dashes")
check(line([p(0, 0)], closed: true).dashed(lengths: [3, 2], phase: 0).elements.isEmpty,
      "closed move has no dashes")
let repeatedStart = line([p(0, 0), p(0, 0), p(10, 0)])
check(repeatedStart.dashed(lengths: [3, 2], phase: 0).elements ==
      segment.dashed(lengths: [3, 2], phase: 0).elements, "repeated start adds no dash")
check(repeatedStart.dashed(lengths: [0, 2], phase: 0).elements ==
      segment.dashed(lengths: [0, 2], phase: 0).elements, "repeated start retains pattern dots")
let long = line([p(0, 0), p(12, 0)])
check(long.dashed(lengths: [3, 2], phase: 0).elements == line([p(0, 0), p(3, 0)]).elements
      + line([p(5, 0), p(8, 0)]).elements + line([p(10, 0), p(12, 0)]).elements, "dash intervals")
check(long.dashed(lengths: [3, 2], phase: -1).elements == long.dashed(lengths: [3, 2], phase: 4).elements, "negative phase")
check(long.dashed(lengths: [3], phase: 0).elements == long.dashed(lengths: [3, 3], phase: 0).elements, "odd pattern")
check(long.dashed(lengths: [3, 0], phase: 2).elements == long.elements, "zero gap is solid")
check(long.dashed(lengths: [], phase: 1).elements == long.elements, "empty pattern")
check(line([p(0, 0), p(4, 0)]).dashed(lengths: [0, 2], phase: 0).elements ==
      line([p(0, 0), p(0, 0)]).elements + line([p(2, 0), p(2, 0)]).elements +
      line([p(4, 0), p(4, 0)]).elements, "zero ink intervals")
let dashedCorner = corner.dashed(lengths: [12, 8], phase: 0)
check(dashedCorner.elements == line([p(0, 0), p(10, 0), p(10, 2)]).elements, "dash crosses corner")
let dashedSquare = square.dashed(lengths: [15, 10], phase: 0)
check(dashedSquare.elements == line([p(0, 0), p(10, 0), p(10, 5)]).elements +
      line([p(5, 10), p(0, 10), p(0, 0)]).elements, "closed dash traverses closing edge")
// The two painted intervals of the 40-unit closed square meet at
// its origin. The butt ends cover the adjacent strips, but the outside
// diagonal is unpainted. The other painted corner retains its miter.
let meetingOutline = square.dashed(lengths: [16, 10], phase: 0)
    .stroked(width: 4, cap: .butt, join: .miter, miterLimit: 10)
check(!inside(meetingOutline, -1.5, -1.5) &&
      inside(meetingOutline, 1, -1) && inside(meetingOutline, -1, 1) &&
      inside(meetingOutline, 11.5, -1.5), "meeting dashes have separate seam caps")
let fullDash = square.dashed(lengths: [45, 5], phase: 0)
check(fullDash.elements == line([p(0, 0), p(10, 0), p(10, 10), p(0, 10), p(0, 0)]).elements,
      "one full-perimeter dash is open")
let fullOutline = fullDash.stroked(width: 4, cap: .butt, join: .miter, miterLimit: 10)
check(!inside(fullOutline, -1.5, -1.5) && inside(fullOutline, 1.5, -1.5) &&
      inside(fullOutline, -1.5, 1.5) && inside(fullOutline, 11.5, -1.5) &&
      !inside(fullOutline, 5, 5), "full dash has butt seam and joined remaining corners")
let multiple = PathCore(elements: long.elements + long.elements)
check(multiple.dashed(lengths: [3, 2], phase: 0).elements ==
      long.dashed(lengths: [3, 2], phase: 0).elements + long.dashed(lengths: [3, 2], phase: 0).elements, "restart pattern")
print("checks: \(checks)")
