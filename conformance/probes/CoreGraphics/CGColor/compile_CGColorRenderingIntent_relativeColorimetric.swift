// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent.relativeColorimetric.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorRenderingIntent_relativeColorimetric(_ r: Recorder) {
    let _: CGColorRenderingIntent = .relativeColorimetric
    r.record("compiled", true)
}
