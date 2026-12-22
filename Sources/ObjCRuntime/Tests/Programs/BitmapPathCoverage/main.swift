// SPDX-License-Identifier: Apache-2.0

import CoreGraphics

var checks = 0
func check(_ condition: Bool, _ name: String) {
    checks += 1
    if !condition { print("failed: \(name)") }
}

func context() -> CGContext {
    CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
}
func pixels(_ c: CGContext) -> [UInt8] {
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    return (0..<c.height).flatMap { row in
        Array(UnsafeBufferPointer(start: bytes + row * c.bytesPerRow, count: c.width * 4))
    }
}
let whole = CGRect(x: 0, y: 0, width: 64, height: 64)
let reference = context()
reference.fill(whole)
for rect in [CGRect.infinite, CGRect(x: -300_000, y: -300_000, width: 600_000, height: 600_000)] {
    let filled = context()
    filled.addRect(rect)
    filled.fillPath()
    check(pixels(filled) == pixels(reference), "large path fill covers bitmap")
    let clipped = context()
    clipped.addRect(rect)
    clipped.clip()
    clipped.fill(whole)
    check(pixels(clipped) == pixels(reference), "large path clip covers bitmap")
    check(clipped.boundingBoxOfClipPath == whole, "large path clip bounds")
    let hole = context()
    hole.addRect(rect)
    hole.addRect(CGRect(x: 16, y: 16, width: 32, height: 32))
    hole.fillPath(using: .evenOdd)
    let expectedHole = context()
    expectedHole.fill(whole)
    expectedHole.clear(CGRect(x: 16, y: 16, width: 32, height: 32))
    check(pixels(hole) == pixels(expectedHole), "large contour preserves even-odd hole")
}
func triangle(_ c: CGContext, extent: CGFloat) {
    c.move(to: CGPoint(x: -extent, y: -extent))
    c.addLine(to: CGPoint(x: extent, y: extent))
    c.addLine(to: CGPoint(x: extent, y: -extent))
    c.closePath()
    c.fillPath()
}
let giantTriangle = context()
let nearTriangle = context()
triangle(giantTriangle, extent: CGFloat.greatestFiniteMagnitude / 2)
triangle(nearTriangle, extent: 128)
check(pixels(giantTriangle) == pixels(nearTriangle), "large diagonal preserves pixel coverage")
let direct = context()
let path = context()
let stripe = CGRect(x: -1000, y: 30, width: 2000, height: 10)
direct.rotate(by: .pi / 4)
path.rotate(by: .pi / 4)
direct.clip(to: stripe)
path.addRect(stripe)
path.clip()
check(direct.boundingBoxOfClipPath == path.boundingBoxOfClipPath, "rotated clip bounds agree")
direct.fill(CGRect(x: -128, y: -128, width: 256, height: 256))
path.fill(CGRect(x: -128, y: -128, width: 256, height: 256))
check(pixels(direct) == pixels(path), "rotated clip masks agree")
let many = Array(repeating: whole, count: 8193)
let arrayFill = context()
arrayFill.setAlpha(0.5)
arrayFill.fill(many)
let oneFill = context()
oneFill.setAlpha(0.5)
oneFill.fill(whole)
check(pixels(arrayFill) == pixels(oneFill), "oversized rectangle array is filled once")
let manyPath = context()
for rect in many { manyPath.addRect(rect) }
manyPath.fillPath(using: .evenOdd)
check(pixels(manyPath) == pixels(reference), "oversized path preserves odd parity")
let manyClip = context()
for rect in many { manyClip.addRect(rect) }
manyClip.addRect(whole)
manyClip.clip(using: .evenOdd)
manyClip.fill(whole)
check(pixels(manyClip) == pixels(context()), "oversized clip preserves even parity")
let cancelled = context()
var reflection = CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: 64, ty: 0)
let clockwise = CGPath(rect: whole, transform: &reflection)
for rect in many {
    cancelled.addRect(rect)
    cancelled.addPath(clockwise)
}
cancelled.fillPath()
check(pixels(cancelled) == pixels(context()), "oversized winding cancels opposite contours")
let manyLines = context()
manyLines.move(to: .zero)
for _ in 0..<32768 { manyLines.addLine(to: .zero) }
manyLines.addLine(to: CGPoint(x: 64, y: 0))
manyLines.addLine(to: CGPoint(x: 64, y: 64))
manyLines.addLine(to: CGPoint(x: 0, y: 64))
manyLines.closePath()
manyLines.fillPath()
check(pixels(manyLines) == pixels(reference), "oversized single contour fills correctly")
// A quadratic written as a cubic leaves rounding noise in the leading coefficient.
for sign in [CGFloat(1), -1] {
    let start = 4 * sign, control = 397 * sign, end = 8 * sign
    let raised = CGMutablePath()
    raised.move(to: CGPoint(x: start, y: start))
    let first = start + 2 * (control - start) / 3, second = end + 2 * (control - end) / 3
    raised.addCurve(to: CGPoint(x: end, y: end), control1: CGPoint(x: first, y: first),
                    control2: CGPoint(x: second, y: second))
    let box = raised.boundingBoxOfPath
    let extreme = sign * (4 + 393.0 * 393.0 / 782.0)
    let low = min(start, extreme, end), high = max(start, extreme, end)
    check(abs(box.minX - low) < 1e-9 && abs(box.maxX - high) < 1e-9 &&
          abs(box.minY - low) < 1e-9 && abs(box.maxY - high) < 1e-9, "raised quadratic path bounds")
}
print("checks: \(checks)")
