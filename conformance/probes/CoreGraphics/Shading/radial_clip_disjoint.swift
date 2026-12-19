// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_radial_clip_disjoint(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    var callbacks = CGFunctionCallbacks(version: 0, evaluate: { _, input, output in
        let t = input[0]
        output[0] = 0.15 + 0.7 * t
        output[1] = 0.35 + 0.3 * t
        output[2] = 0.8 - 0.6 * t
        output[3] = 1
    }, releaseInfo: nil)
    let candidate = CGFunction(info: nil, domainDimension: 1, domain: [0, 1], rangeDimension: 4, range: [0, 1, 0, 1, 0, 1, 0, 1], callbacks: &callbacks)
    guard let function = candidate else { r.record("functionCreated", false); return }
    let shading = CGShading(radialSpace: space, start: CGPoint(x: 32, y: 32), startRadius: 8, end: CGPoint(x: 32, y: 32), endRadius: 24, function: function, extendStart: true, extendEnd: true)
    r.record("created", shading != nil)
    guard let shading else { return }
    let size = 64
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                bitsPerComponent: 8, bytesPerRow: size * 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.clip(to: [CGRect(x: 4, y: 4, width: 20, height: 56), CGRect(x: 40, y: 4, width: 20, height: 56)])
        context.drawShading(shading)
        let points = [(7,32),(15,32),(28,32),(35,32),(45,32),(50,32),(57,32),(62,32)]
        let samples = points.map { x, y in
            let offset = ((size - 1 - y) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
    }
}
