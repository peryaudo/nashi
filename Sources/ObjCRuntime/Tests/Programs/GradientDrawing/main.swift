// SPDX-License-Identifier: Apache-2.0

import CoreGraphics

var checks = 0
func check(_ condition: Bool, _ name: String) {
    checks += 1
    if !condition { print("failed: \(name)") }
}

let space = CGColorSpaceCreateDeviceRGB()
func context() -> CGContext {
    CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 0,
              space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
}
func pixel(_ c: CGContext, _ x: Int, _ y: Int) -> [UInt8] {
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self) + y * c.bytesPerRow + x * 4
    return Array(UnsafeBufferPointer(start: bytes, count: 4))
}
func blank(_ c: CGContext) -> Bool {
    (0..<16).allSatisfy { y in (0..<16).allSatisfy { x in pixel(c, x, y) == [0, 0, 0, 0] } }
}
func gradient(_ components: [CGFloat], _ locations: [CGFloat]) -> CGGradient? {
    CGGradient(colorSpace: space, colorComponents: components, locations: locations, count: locations.count)
}

let red: [CGFloat] = [1, 0, 0, 1, 1, 0, 0, 1]
let solid = gradient(red, [0, 1])!
check(gradient(red, [0, .nan]) == nil, "a NaN location")
check(gradient(red, [0, .infinity]) == nil, "an infinite location")
check(gradient([.nan, 0, 0, 1, 1, 0, 0, 1], [0, 1]) == nil, "a NaN component")
check(CGGradient(colorSpace: space, colorComponents: red, locations: [0, 1], count: -1) == nil, "a negative count")

let start = CGPoint(x: 0, y: 8), end = CGPoint(x: 16, y: 8)
let filled = context()
filled.drawLinearGradient(solid, start: start, end: end, options: [])
check(pixel(filled, 0, 0) == [255, 0, 0, 255] && pixel(filled, 15, 15) == [255, 0, 0, 255], "a solid ramp")

for value in [CGFloat.nan, .infinity, -.infinity] {
    let linear = context()
    linear.drawLinearGradient(solid, start: CGPoint(x: value, y: 8), end: end,
                              options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    check(blank(linear), "a linear start of \(value)")
    let radial = context()
    radial.drawRadialGradient(solid, startCenter: start, startRadius: 0, endCenter: end, endRadius: value,
                              options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    check(blank(radial), "a radial radius of \(value)")
    let transformed = context()
    transformed.scaleBy(x: value, y: 1)
    transformed.drawLinearGradient(solid, start: start, end: end, options: [])
    check(blank(transformed), "a scale of \(value)")
}

let extended = CGColorSpace(name: CGColorSpace.extendedSRGB)!
func headroom(_ value: Float) -> CGGradient? {
    CGGradient(headroom: value, colorSpace: extended, colorComponents: red, locations: [0, 1], count: 2)
}
check(headroom(.nan) == nil && headroom(.infinity) == nil, "a non-finite headroom")
// Probe headroom_solid_channels: the mean byte of solid red at headroom 2 is 230.5.
let mapped = context()
mapped.drawLinearGradient(headroom(2)!, start: start, end: end, options: [])
check((230...231).contains(pixel(mapped, 8, 8)[0]) && pixel(mapped, 8, 8)[1...] == [0, 0, 255], "a headroom of 2")
if CommandLine.arguments.count > 1 {
    // Above headroom 8, a color between SDR white and the headroom is not determined.
    let bright: [CGFloat] = [2, 0, 0, 1, 2, 0, 0, 1]
    let beyond = CGGradient(headroom: 16, colorSpace: extended, colorComponents: bright, locations: [0, 1], count: 2)!
    context().drawLinearGradient(beyond, start: start, end: end, options: [])
    print("returned")
    fatalError()
}
print("checks: \(checks)")
