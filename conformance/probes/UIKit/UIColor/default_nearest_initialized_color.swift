// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_default_nearest_initialized_color(_ r: Recorder) {
    let color = UIColor(white: 0, alpha: 0)
    let quartz = color.cgColor
    r.record("space", quartz.colorSpace?.name as String?)
    r.record("components", quartz.components?.map { Double($0) })
    r.record("alpha", Double(quartz.alpha))
}
