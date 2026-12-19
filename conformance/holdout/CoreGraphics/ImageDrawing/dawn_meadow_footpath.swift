// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_dawn_meadow_footpath(_ r: Recorder) {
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
    
    let rect = CGRect(x: 8, y: 8, width: 32, height: 24)
    c.draw(grid(1), in: rect)
    var points: [(Int, Int)] = [(2, 2)]
    for y in 0..<3 {
        for x in 0..<4 {
            let left = 8 + 8 * x
            let bottom = 8 + 8 * y
            points.append((left + 1, bottom + 1))
            points.append((left + 4, bottom + 4))
            points.append((left + 6, bottom + 6))
        }
    }
    r.record("samples", points.map { sample($0.0, $0.1) }, as: .sample)
}
