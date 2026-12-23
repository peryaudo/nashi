// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_feedback_style_raw_values(_ r: Recorder) {
    typealias Style = UIImpactFeedbackGenerator.FeedbackStyle
    let cases: [(String, Style)] = [
        ("light", .light), ("medium", .medium), ("heavy", .heavy), ("soft", .soft), ("rigid", .rigid),
    ]
    for (name, value) in cases {
        r.record("raw_" + name, value.rawValue)
    }
    for raw in [Int.min, -2, -1, 0, 1, 2, 3, 4, 5, 6, 100, Int.max] {
        let key = "init_\(raw)"
        if let value = Style(rawValue: raw) {
            let match = cases.first { $0.1 == value }?.0 ?? "unlisted"
            r.record(key, [match, "\(value.rawValue)"])
        } else {
            r.record(key, ["nil"])
        }
    }
}
