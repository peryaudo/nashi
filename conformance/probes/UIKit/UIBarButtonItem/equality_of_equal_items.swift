// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_equality_of_equal_items(_ r: Recorder) {
    let first = UIBarButtonItem(title: "Same", style: .plain, target: nil, action: nil)
    let second = UIBarButtonItem(title: "Same", style: .plain, target: nil, action: nil)
    r.record("equals", first == second)
    r.record("isEqual", first.isEqual(second))
    r.record("reflexive", first == first)
    r.record("nil", first.isEqual(nil))
    let a = UIBarItem(), b = UIBarItem()
    r.record("base", a == b)
    let add = UIBarButtonItem(barButtonSystemItem: .add, target: nil, action: nil)
    let otherAdd = UIBarButtonItem(barButtonSystemItem: .add, target: nil, action: nil)
    r.record("systemAdd", add.isEqual(otherAdd))
}
