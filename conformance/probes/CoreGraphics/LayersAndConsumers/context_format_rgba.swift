// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_context_format_rgba(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func describe(_ name: String, _ c: CGContext) {
        r.record(name + "Dimensions", [c.width, c.height, c.bytesPerRow, c.bitsPerComponent, c.bitsPerPixel])
        r.record(name + "BitmapInfo", Int(c.bitmapInfo.rawValue))
        r.record(name + "AlphaInfo", Int(c.alphaInfo.rawValue))
        r.record(name + "SpaceModel", c.colorSpace.map { Int($0.model.rawValue) })
        r.record(name + "Components", c.colorSpace?.numberOfComponents)
        r.record(name + "HasData", c.data != nil)
    }
    let source = bitmap(100, 80)
    let layer = CGLayer(source, size: CGSize(width: 17, height: 9), auxiliaryInfo: nil)!
    describe("layer", layer.context!)
    withExtendedLifetime(source) {}
}
