// SPDX-License-Identifier: Apache-2.0

// Draws a shading whose function is finite only within 0...1 and has no domain,
// and prints pixels before, within and after its ramp. With the argument
// `shadow` it draws under a shadow, which ends the process.
import CoreGraphics

var callbacks = CGFunctionCallbacks(version: 0, evaluate: { _, input, output in
    output[0] = input[0].squareRoot()
    output[1] = (1 - input[0]).squareRoot()
    output[2] = 0
    output[3] = 1
}, releaseInfo: nil)

for extends in [false, true] {
    let function = CGFunction(info: nil, domainDimension: 1, domain: nil, rangeDimension: 4, range: nil,
                              callbacks: &callbacks)!
    let shading = CGShading(axialSpace: CGColorSpaceCreateDeviceRGB(), start: CGPoint(x: 16, y: 32),
                            end: CGPoint(x: 48, y: 32), function: function,
                            extendStart: extends, extendEnd: extends)!
    let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 256,
                            space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    if CommandLine.arguments.dropFirst().first == "shadow" {
        context.setShadow(offset: CGSize(width: 2, height: 2), blur: 0)
    }
    context.drawShading(shading)
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
    for x in [4, 32, 60] {
        let pixel = (0..<4).map { String(bytes[(31 * 64 + x) * 4 + $0]) }
        print(pixel.joined(separator: " "))
    }
}
