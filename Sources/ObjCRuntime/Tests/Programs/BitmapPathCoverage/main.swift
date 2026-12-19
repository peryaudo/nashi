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
print("checks: \(checks)")
