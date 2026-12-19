// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_pearl_meadow_footpath(_ r: Recorder) {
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
    func grid(_ size: Int, _ interpolate: Bool = false) -> CGImage {
        var bytes: [UInt8] = []
        for y in 0..<(3 * size) {
            for x in 0..<(4 * size) {
                bytes += [UInt8(25 + 55 * (x / size)), UInt8(45 + 75 * (y / size)),
                          UInt8(230 - 45 * (x / size)), 255]
            }
        }
        return makeImage(4 * size, 3 * size, bytes, interpolate)
    }
    c.clip(to: [CGRect(x: 4, y: 4, width: 20, height: 20), CGRect(x: 36, y: 36, width: 24, height: 24)])
    c.draw(grid(4), in: CGRect(x: 20, y: 12, width: 16, height: 12), byTiling: true)
    let points = [2,6,10,14,18,22,26,30,34,38,42,46,50,54,58,62].flatMap { y in [2,6,10,14,18,22,26,30,34,38,42,46,50,54,58,62].map { x in (x,y) } }
    r.record("samples", points.map { sample($0.0, $0.1) }, as: .sample)
}
