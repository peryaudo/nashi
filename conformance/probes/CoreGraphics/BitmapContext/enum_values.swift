// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_enum_values(_ r: Recorder) {
    let cases: [CGImageAlphaInfo] = [.premultipliedLast, .premultipliedFirst, .noneSkipLast, .last]
    r.record("alpha", cases.map { $0.rawValue })
    r.record("roundTrip", cases.map { CGImageAlphaInfo(rawValue: $0.rawValue) == $0 })
    r.record("invalid", CGImageAlphaInfo(rawValue: UInt32.max) == nil)
    r.record("order", CGBitmapInfo.byteOrder32Big.rawValue)
    r.record("bitmapRoundTrip", CGBitmapInfo(rawValue: CGBitmapInfo.byteOrder32Big.rawValue) == .byteOrder32Big)
    r.record("blend", [CGBlendMode.normal.rawValue, CGBlendMode.copy.rawValue])
    r.record("rule", [CGPathFillRule.winding.rawValue, CGPathFillRule.evenOdd.rawValue])
}
