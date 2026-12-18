// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent.absoluteColorimetric.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorRenderingIntent_absoluteColorimetric(_ r: Recorder) {
    let _: CGColorRenderingIntent = .absoluteColorimetric
    r.record("compiled", true)
}
