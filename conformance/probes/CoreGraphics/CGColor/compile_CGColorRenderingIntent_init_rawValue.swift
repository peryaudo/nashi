// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent.init(rawValue:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorRenderingIntent_init_rawValue(_ r: Recorder) {
    let _: (Int32) -> CGColorRenderingIntent? = CGColorRenderingIntent.init(rawValue:)
    r.record("compiled", true)
}
