// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_pearl_savanna_anchor(_ r: Recorder) {
    let badges: [(String, UIBarButtonItem.Badge)] = [("big", .count(123456)), ("two", .count(2)), ("minus", .count(-1)), ("word", .string("new")), ("blank", .string("  "))]
    let item = UIBarButtonItem()
    for (name, badge) in badges {
        item.badge = badge
        r.record(name, item.badge?.stringValue)
    }
    r.record("twoEqual", UIBarButtonItem.Badge.count(2) == .count(2))
    r.record("twoWord", UIBarButtonItem.Badge.count(2) == .string("2"))
    r.record("words", UIBarButtonItem.Badge.string("new") == .string("old"))
    var tinted = UIBarButtonItem.Badge.string("new")
    var other = tinted
    tinted.backgroundColor = UIColor(red: 1, green: 1, blue: 0, alpha: 1)
    other.backgroundColor = UIColor(red: 0, green: 1, blue: 1, alpha: 1)
    r.record("tints", tinted == other)
}
