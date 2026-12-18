// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_constant_clear_conversion(_ r: Recorder) {
    let original = CGColor.clear
    let destination = CGColorSpace(name: CGColorSpace.sRGB)!
    let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
    r.record("present", converted != nil)
    r.record("components", converted?.components?.map { Double($0) })
    r.record("bits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("spaceName", converted?.colorSpace?.name as String?)
}
