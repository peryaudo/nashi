// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_extended_float_range_unit(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    var callbacks = CGFunctionCallbacks(version: 0, evaluate: { _, input, output in
        let t = input[0] * 2 - 0.5
        output[0] = t
        output[1] = 0.25
        output[2] = 1 - t
        output[3] = 1
    }, releaseInfo: nil)
    let functionCandidate = CGFunction(info: nil, domainDimension: 1, domain: [0, 1], rangeDimension: 4, range: [0, 1, 0, 1, 0, 1, 0, 1], callbacks: &callbacks)
    r.record("functionCreated", functionCandidate != nil)
    guard let function = functionCandidate else { return }
    let shadingCandidate = CGShading(axialSpace: space, start: CGPoint(x: 16, y: 32), end: CGPoint(x: 48, y: 32), function: function, extendStart: false, extendEnd: false)
    r.record("shadingCreated", shadingCandidate != nil)
    guard let shading = shadingCandidate else { return }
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
        context.drawShading(shading)
        let points = [(20, 32), (27, 32), (35, 32), (43, 32), (45, 32), (43, 12)]
        let samples = points.map { x, y in
            let offset = ((size - 1 - y) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) }
        }
        r.record("components", samples)
        withExtendedLifetime(context) {}
    }
}
