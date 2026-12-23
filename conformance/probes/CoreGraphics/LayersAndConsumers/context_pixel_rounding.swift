// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_context_pixel_rounding(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    let c = bitmap(32, 32)
    let sizes: [(String, CGFloat, CGFloat)] = [("quarter", 10.25, 3.25), ("half", 10.5, 3.5), ("threeQuarters", 10.75, 3.75), ("sliver", 0.25, 0.75)]
    for (name, width, height) in sizes {
        let layer = CGLayer(c, size: CGSize(width: width, height: height), auxiliaryInfo: nil)
        r.record(name, layer?.context.map { [$0.width, $0.height] })
        r.record(name + "Size", layer?.size)
    }
    withExtendedLifetime(c) {}
}
