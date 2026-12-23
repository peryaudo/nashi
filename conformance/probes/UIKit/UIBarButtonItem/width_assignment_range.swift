// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_width_assignment_range(_ r: Recorder) {
    let item = UIBarButtonItem(title: "W", style: .plain, target: nil, action: nil)
    for (name, value) in [("positive", CGFloat(44.5)), ("negative", -5), ("zero", 0), ("infinite", .infinity), ("nan", .nan), ("huge", 1_000_000)] {
        item.width = value
        r.record(name, item.width)
    }
}
