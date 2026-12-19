// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_above_alpha_premultipliedFirst(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    func sample(_ x: Int, _ y: Int) -> [Double] {
        let p = c.data!.assumingMemoryBound(to: UInt8.self)
        let offset = (c.height - 1 - y) * c.bytesPerRow + 4 * x
        return (0..<4).map { Double(p[offset + $0]) / 255 }
    }
    c.setFillColor(red: 0.8, green: 0.2, blue: 0.4, alpha: 1)
    c.fill(CGRect(x: 0, y: 0, width: 64, height: 16))
    c.setFillColor(red: 0.8, green: 0.2, blue: 0.4, alpha: 0.5)
    c.fill(CGRect(x: 0, y: 16, width: 64, height: 16))
    let bytes: [UInt8] = [100,200,100,50,100,200,100,50,100,200,100,50,100,200,100,50]
    let provider = CGDataProvider(data: Data(bytes) as CFData)!
    let source = CGImage(width: 4, height: 1, bitsPerComponent: 8, bitsPerPixel: 32,
                         bytesPerRow: bytes.count, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue),
                         provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("exists", source != nil)
    guard let source else { return }
    c.setFillColor(red: 0, green: 0, blue: 0, alpha: 1)
    c.fill(CGRect(x: 0, y: 16, width: 64, height: 16))
    c.draw(source, in: CGRect(x: 8, y: 0, width: 32, height: 48))
    let points = [(56,8),(56,24),(56,40)] + [8,24,40].flatMap { y in [12,20,28,36].map { x in (x,y) } }
    r.record("samples", points.map { sample($0.0, $0.1) }, as: .sample)
}
