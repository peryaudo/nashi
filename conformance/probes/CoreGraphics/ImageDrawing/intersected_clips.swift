// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_intersected_clips(_ r: Recorder) {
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
                bytes += [UInt8(40 + 60 * (x / size)), UInt8(30 + 90 * (y / size)),
                          UInt8(200 - 50 * (x / size)), 255]
            }
        }
        return makeImage(4 * size, 3 * size, bytes, interpolate)
    }
    c.clip(to: CGRect(x: 12, y: 12, width: 24, height: 16))
    c.clip(to: CGRect(x: 16, y: 8, width: 16, height: 24))
    c.draw(grid(1), in: CGRect(x: 8, y: 8, width: 32, height: 24))
    let points = [(2,2),(10,10),(18,18),(26,26),(38,26)]
    r.record("samples", points.map { sample($0.0, $0.1) }, as: .sample)
}
