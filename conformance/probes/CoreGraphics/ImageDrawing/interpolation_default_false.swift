// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_interpolation_default_false(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    func sample(_ x: Int, _ y: Int) -> [Double] {
        let p = c.data!.assumingMemoryBound(to: UInt8.self)
        let offset = (c.height - 1 - y) * c.bytesPerRow + 4 * x
        return (0..<4).map { Double(p[offset + $0]) / 255 }
    }
    func makeImage(_ width: Int, _ height: Int, _ bytes: [UInt8], _ interpolate: Bool = false,
                   _ alpha: CGImageAlphaInfo = .premultipliedLast) -> CGImage {
        let provider = CGDataProvider(data: Data(bytes) as CFData)!
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                       bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: alpha.rawValue), provider: provider,
                       decode: nil, shouldInterpolate: interpolate, intent: .defaultIntent)!
    }
    c.interpolationQuality = .default
    c.draw(makeImage(2, 1, [0,0,0,255,255,255,255,255], false), in: CGRect(x: 8, y: 8, width: 32, height: 16))
    let points = [(2,2),(16,16),(21,16),(26,16),(32,16)]
    r.record("samples", points.map { sample($0.0, $0.1) }, as: .sample)
}
