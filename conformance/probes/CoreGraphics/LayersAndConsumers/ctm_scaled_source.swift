// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_ctm_scaled_source(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func matrix(_ c: CGContext) -> [CGFloat] {
        let t = c.ctm
        return [t.a, t.b, t.c, t.d, t.tx, t.ty]
    }
    let scales: [(String, CGFloat, CGFloat)] = [("identity", 1, 1), ("double", 2, 2), ("uneven", 3, 1.5)]
    for (name, x, y) in scales {
        let c = bitmap(64, 64)
        c.scaleBy(x: x, y: y)
        let layer = CGLayer(c, size: CGSize(width: 10, height: 6), auxiliaryInfo: nil)!
        r.record(name + "CTM", matrix(layer.context!))
        r.record(name + "Pixels", [layer.context!.width, layer.context!.height])
        withExtendedLifetime(c) {}
    }
}
