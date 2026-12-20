// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

func probe_UIKit_UIColor_dynamic_equality_other_types(_ r: Recorder) {
    var calls: [Int] = []
    let color = UIColor(dynamicProvider: { traits in
        calls.append(traits.userInterfaceStyle.rawValue)
        return .red
    })
    let quartz = color.cgColor
    calls.removeAll()
    r.record("equal", [color.isEqual(nil), color.isEqual("red"), color.isEqual(quartz)])
    r.record("calls", calls)
}
