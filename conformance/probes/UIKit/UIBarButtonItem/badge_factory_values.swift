// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_badge_factory_values(_ r: Recorder) {
    let badges: [(String, UIBarButtonItem.Badge)] = [
        ("zero", .count(0)), ("one", .count(1)), ("thousand", .count(1000)), ("negative", .count(-7)),
        ("indicator", .indicator()), ("empty", .string("")), ("letter", .string("a")),
    ]
    for (name, badge) in badges {
        r.record(name + ".string", badge.stringValue)
        r.record(name + ".nils", [badge.backgroundColor == nil, badge.foregroundColor == nil, badge.font == nil])
    }
}
