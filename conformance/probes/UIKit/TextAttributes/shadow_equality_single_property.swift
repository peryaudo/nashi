// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_shadow_equality_single_property(_ r: Recorder) {
    let base = NSShadow()
    let offset = NSShadow()
    offset.shadowOffset = CGSize(width: 1, height: 0)
    let blur = NSShadow()
    blur.shadowBlurRadius = 1
    let color = NSShadow()
    color.shadowColor = UIColor.red
    let none = NSShadow()
    none.shadowColor = nil
    for (name, other) in [("offset", offset), ("blur", blur), ("color", color), ("nilColor", none)] {
        r.record(name, base == other)
        r.record("\(name).hashEqual", base.hash == other.hash)
    }
}
