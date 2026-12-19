// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_hsb_saturation_negative_infinity(_ r: Recorder) {
    let color = UIColor(hue: 0.35, saturation: -.infinity, brightness: 0.8, alpha: 0.7)
    let quartz = color.cgColor
    r.record("value" + ".space", quartz.colorSpace?.name as String?)
    r.record("value" + ".components", quartz.components?.map { Double($0) })
    r.record("value" + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("value" + ".alpha", Double(quartz.alpha))
    r.record("value" + ".alphaBits", String(Double(quartz.alpha).bitPattern, radix: 16))
}
