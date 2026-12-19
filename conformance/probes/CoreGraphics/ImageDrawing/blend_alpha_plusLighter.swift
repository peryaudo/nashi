// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_blend_alpha_plusLighter(_ r: Recorder) {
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
    c.setFillColor(red: 0.05, green: 0.9, blue: 0.7, alpha: 1)
    c.fill(CGRect(x: 0, y: 0, width: 64, height: 16))
    c.setFillColor(red: 0.05, green: 0.9, blue: 0.7, alpha: 0.5)
    c.fill(CGRect(x: 0, y: 16, width: 64, height: 16))
    c.clip(to: CGRect(x: 4, y: 0, width: 48, height: 48))
    c.setBlendMode(.plusLighter)
    c.setAlpha(0.5)
    c.draw(makeImage(3, 1, [242,179,204,255,145,107,122,153,0,0,0,0], false, .premultipliedLast), in: CGRect(x: 8, y: 0, width: 24, height: 48))
    let points = [8,24,40].flatMap { y in [2,6,12,20,28,40,56].map { x in (x,y) } }
    r.record("samples", points.map { sample($0.0, $0.1) }, as: .sample)
}
