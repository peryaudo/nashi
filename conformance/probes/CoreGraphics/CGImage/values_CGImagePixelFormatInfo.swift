// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_values_CGImagePixelFormatInfo(_ r: Recorder) {
    let values: [CGImagePixelFormatInfo] = [.mask, .packed, .RGB555, .RGB565, .RGB101010, .RGBCIF10]
    r.record("raw", values.map { $0.rawValue })
    r.record("debug", values.map { $0.debugDescription })
    r.record("all", CGImagePixelFormatInfo.allCases.map { $0.rawValue })
    r.record("unknown", CGImagePixelFormatInfo(rawValue: 123456)?.rawValue)
}
