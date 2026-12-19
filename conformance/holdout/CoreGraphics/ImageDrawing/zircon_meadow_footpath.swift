// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_zircon_meadow_footpath(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    func sample(_ x: Int, _ y: Int) -> [Double] {
        let p = c.data!.assumingMemoryBound(to: UInt8.self)
        let offset = (c.height - 1 - y) * c.bytesPerRow + 4 * x
        return (0..<4).map { Double(p[offset + $0]) / 255 }
    }
    let source = CGContext(data: nil,width: 8,height: 8,bitsPerComponent: 8,bytesPerRow: 0,space: CGColorSpaceCreateDeviceRGB(),bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    source.setFillColor(red: 0.4,green: 0.2,blue: 0.8,alpha: 0.6)
    source.fill(CGRect(x:0,y:0,width:8,height:8))
    c.draw(source.makeImage()!, in: CGRect(x: 8,y: 8,width: 16,height: 16))
    let points = [(2,2),(16,16)]
    r.record("samples", points.map { sample($0.0, $0.1) }, as: .sample)
}
