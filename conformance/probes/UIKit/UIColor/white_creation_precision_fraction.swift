// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_white_creation_precision_fraction(_ r: Recorder) {
    let color = UIColor(white: 1.0 / 3.0, alpha: 0.7)
    let quartz = color.cgColor
    r.record("value" + ".space", quartz.colorSpace?.name as String?)
    r.record("value" + ".count", quartz.numberOfComponents)
    r.record("value" + ".components", quartz.components?.map { Double($0) })
    r.record("value" + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("value" + ".alpha", Double(quartz.alpha))
}
