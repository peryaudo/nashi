// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_meadow_hollow_extents(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    let c = bitmap(20, 20)
    let sizes: [(String, CGFloat, CGFloat)] = [("flat", 6, 0), ("inward", 7, -3), ("odd", 5.75, 2.5)]
    for (name, width, height) in sizes {
        let layer = CGLayer(c, size: CGSize(width: width, height: height), auxiliaryInfo: nil)
        r.record(name + "Nil", layer == nil)
        r.record(name + "Size", layer?.size)
        r.record(name + "Pixels", layer?.context.map { [$0.width, $0.height] })
    }
    withExtendedLifetime(c) {}
}
