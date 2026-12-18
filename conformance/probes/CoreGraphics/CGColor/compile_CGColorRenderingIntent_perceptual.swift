// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent.perceptual.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorRenderingIntent_perceptual(_ r: Recorder) {
    let _: CGColorRenderingIntent = .perceptual
    r.record("compiled", true)
}
