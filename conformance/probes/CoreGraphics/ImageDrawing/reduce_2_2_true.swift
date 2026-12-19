// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_reduce_2_2_true(_ r: Recorder) {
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
    var bytes: [UInt8] = []
    let levels: [UInt8] = [20, 80, 140, 200]
    for y in 0..<16 {
        for x in 0..<16 {
            let colors: [[UInt8]] = [[255,0,0,255],[0,255,0,255],[0,0,255,255],[255,255,255,255]]
            bytes += colors[(y % 2) * 2 + x % 2]
        }
    }
    c.translateBy(x: 0, y: 24)
    c.scaleBy(x: 1, y: -1)
    c.draw(makeImage(16, 16, bytes), in: CGRect(x: 8, y: 8, width: 8, height: 8))
    let points = [(2,2),(10,10),(12,12),(14,14)]
    r.record("samples", points.map { sample($0.0, $0.1) }, as: .sample)
}
