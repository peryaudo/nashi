// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_shell_beneath_sand(_ r: Recorder) {
    let color = UIColor(white: 0.47, alpha: 0.81)
    var v0: CGFloat = 11
    var v1: CGFloat = 12
    let ok = color.getWhite(&v0, alpha: &v1)
    let values = [v0, v1]
    r.record("value" + ".success", ok)
    r.record("value" + ".values", values.map { Double($0) })
    r.record("value" + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
}
