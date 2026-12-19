// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_convert_own_device_rgb(_ r: Recorder) {
    let original = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0.1, 0.1, 0.1, 0.37])!
    let destination = original.colorSpace!
    let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
    r.record("present", converted != nil)
    r.record("identical", converted === original)
    r.record("equal", converted == original)
    r.record("space", converted?.colorSpace?.name as String?)
    r.record("components", converted?.components?.map { Double($0) })
    r.record("unchanged", converted?.components == original.components)
    r.record("floatPrecision", converted?.components?.dropLast().map { Double($0) == Double(Float($0)) })
}
