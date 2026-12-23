// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_ctm_rotated_translated_source(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func matrix(_ c: CGContext) -> [CGFloat] {
        let t = c.ctm
        return [t.a, t.b, t.c, t.d, t.tx, t.ty]
    }
    let moved = bitmap(64, 64)
    moved.translateBy(x: 5, y: 9)
    let turned = bitmap(64, 64)
    turned.rotate(by: .pi / 2)
    let flipped = bitmap(64, 64)
    flipped.translateBy(x: 0, y: 64)
    flipped.scaleBy(x: 1, y: -1)
    for (name, c) in [("moved", moved), ("turned", turned), ("flipped", flipped)] {
        let layer = CGLayer(c, size: CGSize(width: 10, height: 6), auxiliaryInfo: nil)!
        r.record(name + "CTM", matrix(layer.context!))
        r.record(name + "Pixels", [layer.context!.width, layer.context!.height])
    }
}
