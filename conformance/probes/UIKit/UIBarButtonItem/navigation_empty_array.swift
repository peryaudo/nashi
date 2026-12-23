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
func probe_UIKit_UIBarButtonItem_navigation_empty_array(_ r: Recorder) {
    let nav = UINavigationItem(title: "N")
    let a = UIBarButtonItem(), b = UIBarButtonItem(), c = UIBarButtonItem()
    let known = [("a", a), ("b", b), ("c", c)]
    nav.leftBarButtonItems = []
    nav.rightBarButtonItems = []
    state(r, "empty", nav, known)
    nav.leftBarButtonItems = [a]
    nav.leftBarButtonItems = []
    state(r, "emptied", nav, known)
    nav.leftBarButtonItem = nil
    state(r, "nilOnEmpty", nav, known)
}
