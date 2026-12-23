// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_context_format_gray_alpha(_ r: Recorder) {
    func describe(_ name: String, _ c: CGContext) {
        r.record(name + "Dimensions", [c.width, c.height, c.bytesPerRow, c.bitsPerComponent, c.bitsPerPixel])
        r.record(name + "BitmapInfo", Int(c.bitmapInfo.rawValue))
        r.record(name + "AlphaInfo", Int(c.alphaInfo.rawValue))
        r.record(name + "SpaceModel", c.colorSpace.map { Int($0.model.rawValue) })
        r.record(name + "Components", c.colorSpace?.numberOfComponents)
        r.record(name + "HasData", c.data != nil)
    }
    let gray = CGContext(data: nil, width: 40, height: 40, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    let mask = CGContext(data: nil, width: 40, height: 40, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
    let size = CGSize(width: 13, height: 7)
    describe("gray", CGLayer(gray, size: size, auxiliaryInfo: nil)!.context!)
    describe("mask", CGLayer(mask, size: size, auxiliaryInfo: nil)!.context!)
    withExtendedLifetime((gray, mask)) {}
}
