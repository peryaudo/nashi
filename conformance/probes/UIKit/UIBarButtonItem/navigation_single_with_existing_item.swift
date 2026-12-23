// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private func state(_ r: Recorder, _ k: String, _ nav: UINavigationItem, _ known: [(String, UIBarButtonItem)]) {
    func name(_ item: UIBarButtonItem?) -> String? {
        guard let item else { return nil }
        return known.first { $0.1 === item }?.0 ?? "?"
    }
    r.record(k + ".left", name(nav.leftBarButtonItem))
    r.record(k + ".lefts", nav.leftBarButtonItems.map { $0.map { name($0) ?? "" } })
    r.record(k + ".right", name(nav.rightBarButtonItem))
    r.record(k + ".rights", nav.rightBarButtonItems.map { $0.map { name($0) ?? "" } })
}

@MainActor
func probe_UIKit_UIBarButtonItem_navigation_single_with_existing_item(_ r: Recorder) {
    let nav = UINavigationItem(title: "N")
    let a = UIBarButtonItem(), b = UIBarButtonItem(), c = UIBarButtonItem()
    let known = [("a", a), ("b", b), ("c", c)]
    nav.leftBarButtonItems = [a, b]
    nav.leftBarButtonItem = b
    state(r, "second", nav, known)
    nav.rightBarButtonItems = [a, b, c]
    nav.rightBarButtonItem = c
    state(r, "last", nav, known)
    nav.rightBarButtonItem = c
    state(r, "again", nav, known)
    nav.leftBarButtonItems = [a, b, b]
    nav.leftBarButtonItem = b
    state(r, "repeated", nav, known)
}
