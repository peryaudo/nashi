// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_solid_color_pattern(_ r: Recorder) {
    let color = CGColor(red: 0.2, green: 0.6, blue: 0.8, alpha: 1)
    r.record("nilPattern", color.pattern == nil)
}
