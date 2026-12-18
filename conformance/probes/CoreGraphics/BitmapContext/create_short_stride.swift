// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_create_short_stride(_ r: Recorder) {
    let c = CGContext(data: nil, width: 20, height: 20, bitsPerComponent: 8, bytesPerRow: 76, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    r.record("created", c != nil)
}
