// SPDX-License-Identifier: Apache-2.0

import CoreGraphics

var checks = 0
func check(_ condition: Bool, _ name: String) {
    checks += 1
    if !condition { print("failed: \(name)") }
}

func context(_ space: CGColorSpace = CGColorSpaceCreateDeviceRGB(),
             alpha: CGImageAlphaInfo = .premultipliedLast) -> CGContext {
    CGContext(data: nil, width: 32, height: 32, bitsPerComponent: 8, bytesPerRow: 0,
              space: space, bitmapInfo: alpha.rawValue)!
}
func pixels(_ c: CGContext) -> [UInt8] {
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    return (0..<c.height).flatMap { row in
        Array(UnsafeBufferPointer(start: bytes + row * c.bytesPerRow, count: c.width * c.bitsPerPixel / 8))
    }
}
let whole = CGRect(x: 0, y: 0, width: 32, height: 32)

// A cell covered whole, so that a tiling of whole pixels equals a solid fill.
var solidCallbacks = CGPatternCallbacks(version: 0, drawPattern: { _, c in
    c.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
    c.fill(CGRect(x: -16, y: -16, width: 48, height: 48))
}, releaseInfo: nil)
func pattern(bounds: CGRect = CGRect(x: 0, y: 0, width: 8, height: 8),
             matrix: CGAffineTransform = .identity, step: CGFloat = 8,
             info: UnsafeMutableRawPointer? = nil) -> CGPattern {
    CGPattern(info: info, bounds: bounds, matrix: matrix, xStep: step, yStep: step,
              tiling: .constantSpacing, isColored: true, callbacks: &solidCallbacks)!
}
func paint(_ c: CGContext, _ pattern: CGPattern, alpha: CGFloat = 1) {
    c.setFillColorSpace(CGColorSpace(patternBaseSpace: nil)!)
    c.setFillPattern(pattern, colorComponents: [alpha])
    c.fill(whole)
}

if CommandLine.arguments.count > 1 {
    let c = context()
    switch CommandLine.arguments[1] {
    case "capturing-draw":
        let count = CommandLine.arguments.count
        _ = CGPatternCallbacks(version: 0, drawPattern: { _, _ in print(count) }, releaseInfo: nil)
    case "capturing-release":
        let count = CommandLine.arguments.count
        _ = CGPatternCallbacks(version: 0, drawPattern: nil, releaseInfo: { _ in print(count) })
    case "nan-bounds": paint(c, pattern(bounds: CGRect(x: 0, y: 0, width: CGFloat.nan, height: 8)))
    case "infinite-bounds": paint(c, pattern(bounds: CGRect(x: 0, y: 0, width: CGFloat.infinity, height: 8)))
    case "nan-matrix": paint(c, pattern(matrix: CGAffineTransform(translationX: .nan, y: 0)))
    case "nan-step": paint(c, pattern(step: .nan))
    case "infinite-step": paint(c, pattern(step: .infinity))
    case "tiny-step": paint(c, pattern(step: 0.01))
    case "huge-cell": paint(c, pattern(step: 1e9))
    case "nan-phase":
        c.setPatternPhase(CGSize(width: CGFloat.nan, height: 0))
        paint(c, pattern())
    default: print("unknown argument")
    }
    print("returned")
    fatalError()
}

for (space, alpha, name) in [(CGColorSpaceCreateDeviceRGB(), CGImageAlphaInfo.premultipliedLast, "rgb"),
                             (CGColorSpaceCreateDeviceGray(), .premultipliedLast, "gray alpha"),
                             (CGColorSpaceCreateDeviceGray(), .none, "gray"),
                             (CGColorSpaceCreateDeviceGray(), .alphaOnly, "alpha only")] {
    let tiled = context(space, alpha: alpha)
    paint(tiled, pattern())
    let solid = context(space, alpha: alpha)
    solid.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1)
    solid.fill(whole)
    check(pixels(tiled) == pixels(solid), "\(name) bitmap")
}

// Partly covered pixels, of a shape and of a clip, are antialiased as under a
// solid fill, within the rounding of compositing.
for (space, name) in [(CGColorSpaceCreateDeviceRGB(), "rgb"), (CGColorSpaceCreateDeviceGray(), "gray")] {
    for (mode, modeName) in [(CGBlendMode.normal, "normal"), (.copy, "copy")] {
        for alpha in [CGFloat(1), 0.5] {
            func draw(_ c: CGContext, patterned: Bool) {
                c.setFillColor(red: 0.1, green: 0.3, blue: 0.8, alpha: 1)
                c.fill(whole)
                c.addEllipse(in: CGRect(x: 1.5, y: 1.5, width: 29, height: 29))
                c.clip()
                c.setBlendMode(mode)
                if patterned {
                    c.setFillColorSpace(CGColorSpace(patternBaseSpace: nil)!)
                    c.setFillPattern(pattern(), colorComponents: [alpha])
                } else {
                    c.setFillColor(red: 0.9, green: 0.2, blue: 0.1, alpha: alpha)
                }
                c.fill(CGRect(x: 0.25, y: 3.5, width: 20.5, height: 17.25))
                c.move(to: CGPoint(x: 2, y: 30))
                c.addLine(to: CGPoint(x: 31, y: 11.5))
                c.addLine(to: CGPoint(x: 25, y: 31))
                c.fillPath()
            }
            let tiled = context(space), solid = context(space)
            draw(tiled, patterned: true)
            draw(solid, patterned: false)
            let worst = zip(pixels(tiled), pixels(solid)).map { abs(Int($0) - Int($1)) }.max()!
            check(worst <= 1, "\(name) \(modeName) \(alpha) antialiasing differs by \(worst)")
        }
    }
}

// A NaN component is clamped to zero, as NaN color components are.
let invisible = context()
paint(invisible, pattern(), alpha: .nan)
check(pixels(invisible).allSatisfy { $0 == 0 }, "NaN alpha paints nothing")

// A translation far outside the bitmap still leaves the lattice over it.
let near = context(), far = context()
paint(near, pattern())
far.setPatternPhase(CGSize(width: 8 * 1_000_000, height: -8 * 1_000_000))
paint(far, pattern())
check(pixels(near) == pixels(far), "distant phase")

// The release callback runs when the state that held the pattern is replaced,
// and may use the context.
final class Releases {
    var count = 0
    let context: CGContext
    init(_ context: CGContext) { self.context = context }
}
let releases = Releases(context())
let info = Unmanaged.passUnretained(releases).toOpaque()
var releasing = CGPatternCallbacks(version: 0, drawPattern: nil, releaseInfo: { info in
    let releases = Unmanaged<Releases>.fromOpaque(info!).takeUnretainedValue()
    releases.count += 1
    releases.context.saveGState()
    releases.context.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
    releases.context.setStrokeColor(red: 0, green: 0, blue: 1, alpha: 1)
    releases.context.restoreGState()
})
func holdPattern(_ set: (CGPattern) -> Void) {
    set(CGPattern(info: info, bounds: CGRect(x: 0, y: 0, width: 8, height: 8), matrix: .identity,
                  xStep: 8, yStep: 8, tiling: .noDistortion, isColored: true, callbacks: &releasing)!)
}
let patternSpace = CGColorSpace(patternBaseSpace: nil)!
releases.context.setFillColorSpace(patternSpace)
holdPattern { releases.context.setFillPattern($0, colorComponents: [1]) }
check(releases.count == 0, "held by the fill")
releases.context.setFillColor(gray: 0, alpha: 1)
check(releases.count == 1, "released by a solid fill")
releases.context.setStrokeColorSpace(patternSpace)
holdPattern { releases.context.setStrokePattern($0, colorComponents: [1]) }
releases.context.setStrokeColorSpace(patternSpace)
check(releases.count == 2, "released by a new stroke space")
releases.context.saveGState()
releases.context.setFillColorSpace(patternSpace)
holdPattern { releases.context.setFillPattern($0, colorComponents: [1]) }
releases.context.restoreGState()
check(releases.count == 3, "released by restoring the state")

check(CGPatternCallbacks().drawPattern == nil && solidCallbacks.drawPattern != nil, "callback presence")
var copied = CGPatternCallbacks()
copied.drawPattern = solidCallbacks.drawPattern
let through = context()
copied.drawPattern?(nil, through)
check(pixels(through).contains { $0 != 0 }, "a stored callback is callable")

print("checks: \(checks)")
