// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_radial_extended_paint_2(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
        var callbacks = CGFunctionCallbacks(version: 0, evaluate: { _, input, output in
            let t = input[0]
            output[0] = 0.15 + 0.7 * t
            output[1] = 0.35 + 0.3 * t
            output[2] = 0.8 - 0.6 * t
            output[3] = 1
        }, releaseInfo: nil)
        let candidate = CGFunction(info: nil, domainDimension: 1, domain: [0, 1], rangeDimension: 4, range: [0, 1, 0, 1, 0, 1, 0, 1], callbacks: &callbacks)
        guard let function = candidate else { r.record("functionCreated", false); return }
        let shading = CGShading(radialHeadroom: 2, space: space, start: CGPoint(x: 32, y: 32), startRadius: 8, end: CGPoint(x: 32, y: 32), endRadius: 24, function: function, extendStart: false, extendEnd: false)
        r.record("created", shading != nil)
        guard let shading else { return }
        let size = 64
        var bytes = [UInt8](repeating: 0, count: size * size * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                    bitsPerComponent: 8, bytesPerRow: size * 4,
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.drawShading(shading)
            let points = [(32, 32), (37, 32), (43, 32), (48, 32), (52, 32), (32, 48), (59, 32), (60, 32)]
            let samples = points.map { x, y in
                let offset = ((size - 1 - y) * size + x) * 4
                return (0..<4).map { Double(buffer[offset + $0]) / 255 }
            }
            r.record("samples", samples, as: .sample)
        }
    }
}
