// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_default_initializer(_ r: Recorder) {
    let color = UIColor()
    let quartz = color.cgColor
    r.record("space", quartz.colorSpace?.name as String?)
    r.record("components", quartz.components?.map { Double($0) })
}
