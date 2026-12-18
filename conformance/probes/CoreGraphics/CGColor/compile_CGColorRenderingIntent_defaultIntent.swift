// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent.defaultIntent.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorRenderingIntent_defaultIntent(_ r: Recorder) {
    let _: CGColorRenderingIntent = .defaultIntent
    r.record("compiled", true)
}
