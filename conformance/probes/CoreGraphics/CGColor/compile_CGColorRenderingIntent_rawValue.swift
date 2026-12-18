// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent.rawValue.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorRenderingIntent_rawValue(_ r: Recorder) {
    let _: (CGColorRenderingIntent) -> Int32 = { $0.rawValue }
    r.record("compiled", true)
}
