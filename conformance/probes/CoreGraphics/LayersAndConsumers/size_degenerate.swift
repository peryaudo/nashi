// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_size_degenerate(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    let c = bitmap(32, 32)
    let sizes: [(String, CGFloat, CGFloat)] = [("zeroBoth", 0, 0), ("zeroWidth", 0, 10), ("zeroHeight", 10, 0), ("negative", -10, 8), ("fraction", 10.5, 3.25)]
    for (name, width, height) in sizes {
        let layer = CGLayer(c, size: CGSize(width: width, height: height), auxiliaryInfo: nil)
        r.record(name + "Nil", layer == nil)
        r.record(name + "Size", layer?.size)
        r.record(name + "Pixels", layer?.context.map { [$0.width, $0.height] })
    }
    withExtendedLifetime(c) {}
}
