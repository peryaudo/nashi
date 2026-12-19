// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_cropped_bit_image(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    func sample(_ x: Int, _ y: Int) -> [Double] {
        let p = c.data!.assumingMemoryBound(to: UInt8.self)
        let offset = (c.height - 1 - y) * c.bytesPerRow + 4 * x
        return (0..<4).map { Double(p[offset + $0]) / 255 }
    }
    let bytes = Data((0..<40).map { UInt8(17 + $0 * 5) })
    let source = CGImage(width: 13,height: 5,bitsPerComponent: 1,bitsPerPixel: 1,bytesPerRow: 8,space: CGColorSpaceCreateDeviceGray(),bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),provider: CGDataProvider(data: bytes as CFData)!,decode: nil,shouldInterpolate: false,intent: .defaultIntent)!
    c.draw(source.cropping(to: CGRect(x: 2,y: 0,width: 5,height: 3))!,in: CGRect(x: 8,y: 8,width: 40,height: 24))
    let points = [(2,2)] + (0..<3).flatMap { y in (0..<5).map { x in (12+8*x,12+8*y) } }
    r.record("samples", points.map { sample($0.0, $0.1) }, as: .sample)
}
