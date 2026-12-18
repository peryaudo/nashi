// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_create_five_bits(_ r: Recorder) {
    let c = CGContext(data: nil, width: 20, height: 20, bitsPerComponent: 5, bytesPerRow: 80, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    r.record("created", c != nil)
}
