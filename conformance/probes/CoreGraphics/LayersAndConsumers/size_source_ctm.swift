// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_size_source_ctm(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    let scaled = bitmap(64, 64)
    scaled.scaleBy(x: 2, y: 2)
    let moved = bitmap(64, 64)
    moved.translateBy(x: 7, y: 11)
    let first = CGLayer(scaled, size: CGSize(width: 10, height: 6), auxiliaryInfo: nil)!
    let second = CGLayer(moved, size: CGSize(width: 10, height: 6), auxiliaryInfo: nil)!
    r.record("scaledSize", first.size)
    r.record("translatedSize", second.size)
    withExtendedLifetime((scaled, moved)) {}
}
