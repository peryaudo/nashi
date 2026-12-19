// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_bitmap_constants(_ r: Recorder) {
    let values: [CGBitmapInfo] = [.alphaInfoMask, .floatInfoMask, .byteOrderMask, .floatComponents, .byteOrderDefault, .byteOrder16Little, .byteOrder32Little, .byteOrder16Big, .byteOrder32Big, kCGBitmapByteOrder16Host, kCGBitmapByteOrder32Host]
    r.record("raw", values.map { $0.rawValue })
    r.record("debug", values.map { String(reflecting: $0) })
}
