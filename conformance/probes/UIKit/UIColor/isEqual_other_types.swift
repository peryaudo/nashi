// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_isEqual_other_types(_ r: Recorder) {
    let color = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7)
    r.record("nil", color.isEqual(nil))
    r.record("string", color.isEqual("color"))
    r.record("cgColor", color.isEqual(color.cgColor))
}
