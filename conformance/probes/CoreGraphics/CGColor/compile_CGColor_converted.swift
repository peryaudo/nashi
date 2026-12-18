// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.converted(to:intent:options:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_converted(_ r: Recorder) {
    let _: (CGColor, CGColorSpace, CGColorRenderingIntent, CFDictionary?) -> CGColor? = { $0.converted(to: $1, intent: $2, options: $3) }
    r.record("compiled", true)
}
