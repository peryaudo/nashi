// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_extended_float_fill_control(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let colorCandidate = CGColor(colorSpace: space, components: [-0.25, 0.5, 1.25, 1])
    r.record("colorCreated", colorCandidate != nil)
    guard let color = colorCandidate else { return }
    let size = 64
    let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
        | CGBitmapInfo.floatComponents.rawValue
        | CGBitmapInfo.byteOrder32Little.rawValue
    var components = [Float](repeating: 0, count: size * size * 4)
    components.withUnsafeMutableBufferPointer { buffer in
        let candidate = CGContext(data: UnsafeMutableRawPointer(buffer.baseAddress!), width: size, height: size,
                                  bitsPerComponent: 32, bytesPerRow: size * 16,
                                  space: space, bitmapInfo: bitmapInfo)
        r.record("contextCreated", candidate != nil)
        guard let context = candidate else { return }
        r.record("bitsPerComponent", context.bitsPerComponent)
        r.record("bitsPerPixel", context.bitsPerPixel)
        context.setFillColor(color)
        context.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
        let points = [(20, 32), (27, 32), (35, 32), (43, 32), (45, 32), (43, 12)]
        let samples = points.map { x, y in
            let offset = ((size - 1 - y) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) }
        }
        r.record("components", samples)
        withExtendedLifetime(context) {}
    }
}
