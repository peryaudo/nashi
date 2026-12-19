// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_preserved_path_and_fill(_ r: Recorder) {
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
    let shading = CGShading(axialSpace: space, start: CGPoint(x: 16, y: 32), end: CGPoint(x: 48, y: 32), function: function, extendStart: false, extendEnd: false)
    r.record("created", shading != nil)
    guard let shading else { return }
    let size = 64
    var bytes = [UInt8](repeating: 0, count: size * size * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: size, height: size,
                                bitsPerComponent: 8, bytesPerRow: size * 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.setFillColor(red: 0.2, green: 0.7, blue: 0.3, alpha: 1)
        context.addRect(CGRect(x: 20, y: 20, width: 12, height: 24))
        context.drawShading(shading)
        r.record("pathEmpty", context.isPathEmpty)
        let before = [23, 27].map { x in
            let offset = (31 * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("beforeFill", before, as: .sample)
        context.fillPath()
        let points = [(4,32),(23,32),(27,32),(39,32),(39,12),(60,32)]
        let samples = points.map { x, y in
            let offset = ((size - 1 - y) * size + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record("samples", samples, as: .sample)
    }
}
