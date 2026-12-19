// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_kite_above_field(_ r: Recorder) {
    let color = UIColor(hue: 0.19, saturation: 0.77, brightness: 0.43, alpha: 0.82)
    let quartz = color.cgColor
    r.record("value" + ".space", quartz.colorSpace?.name as String?)
    r.record("value" + ".count", quartz.numberOfComponents)
    r.record("value" + ".components", quartz.components?.map { Double($0) })
    r.record("value" + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("value" + ".alpha", Double(quartz.alpha))
}
