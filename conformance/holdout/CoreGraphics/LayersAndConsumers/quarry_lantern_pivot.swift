// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_quarry_lantern_pivot(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    let c = bitmap(48, 48)
    c.translateBy(x: 3, y: 4)
    c.scaleBy(x: 2.5, y: 2.5)
    c.rotate(by: .pi)
    let layer = CGLayer(c, size: CGSize(width: 9, height: 5), auxiliaryInfo: nil)!
    let t = layer.context!.ctm
    r.record("matrix", [t.a, t.b, t.c, t.d, t.tx, t.ty])
    r.record("pixels", [layer.context!.width, layer.context!.height])
    r.record("size", layer.size)
    withExtendedLifetime(c) {}
}
