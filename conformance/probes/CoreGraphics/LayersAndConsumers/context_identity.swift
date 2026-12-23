// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_context_identity(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    let c = bitmap(16, 16)
    let layer = CGLayer(c, size: CGSize(width: 8, height: 8), auxiliaryInfo: nil)!
    let first = layer.context
    let second = layer.context
    r.record("nil", first == nil)
    r.record("same", first === second)
    r.record("isSource", first === c)
    withExtendedLifetime(c) {}
}
