// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorRenderingIntent.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_type_CGColorRenderingIntent(_ r: Recorder) {
    let _: CGColorRenderingIntent.Type = CGColorRenderingIntent.self
    r.record("compiled", true)
}
