// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_mask_row_order(_ r: Recorder) {
    let c = CGContext(data: nil, width: 40, height: 40, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    let bytes: [UInt8] = [0, 32, 64, 96, 128, 160, 192, 224, 255]
    let source = CGImage(maskWidth: 3, height: 3, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 3,
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil, shouldInterpolate: false)!
    c.setFillColor(red: 0.2, green: 0.6, blue: 1, alpha: 1)
    c.draw(source, in: CGRect(x: 8, y: 8, width: 24, height: 24))

    func sample(_ x: Int, _ y: Int) -> [Double] {
        let p = c.data!.assumingMemoryBound(to: UInt8.self)
        let offset = (c.height - 1 - y) * c.bytesPerRow + 4 * x
        return (0..<4).map { Double(p[offset + $0]) / 255 }
    }
    let points = [28, 20, 12].flatMap { y in [12, 20, 28].map { x in (x, y) } }
    r.record("samplesFromTop", points.map { sample($0.0, $0.1) }, as: .sample)
    r.record("outside", sample(2, 2), as: .sample)
}
