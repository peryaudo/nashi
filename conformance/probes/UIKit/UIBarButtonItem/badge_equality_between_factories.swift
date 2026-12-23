// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_badge_equality_between_factories(_ r: Recorder) {
    r.record("sameCount", UIBarButtonItem.Badge.count(1) == .count(1))
    r.record("otherCount", UIBarButtonItem.Badge.count(1) == .count(2))
    r.record("countAndString", UIBarButtonItem.Badge.count(1) == .string("1"))
    r.record("indicatorAndZero", UIBarButtonItem.Badge.indicator() == .count(0))
    r.record("indicatorAndEmpty", UIBarButtonItem.Badge.indicator() == .string(""))
    r.record("indicators", UIBarButtonItem.Badge.indicator() == .indicator())
    r.record("strings", UIBarButtonItem.Badge.string("x") == .string("x"))
}
