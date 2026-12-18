// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent.saturation.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorRenderingIntent_saturation(_ r: Recorder) {
    let _: CGColorRenderingIntent = .saturation
    r.record("compiled", true)
}
