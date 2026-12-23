// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_hazel_tundra_beacon(_ r: Recorder) {
    let screen = UIViewController()
    let nav = screen.navigationItem
    let x = UIBarButtonItem(), y = UIBarButtonItem(), z = UIBarButtonItem(), w = UIBarButtonItem()
    func label(_ item: UIBarButtonItem?) -> String? {
        guard let item else { return nil }
        return [("x", x), ("y", y), ("z", z), ("w", w)].first { $0.1 === item }?.0 ?? "?"
    }
    func note(_ k: String) {
        r.record(k + ".l", label(nav.leftBarButtonItem))
        r.record(k + ".ls", nav.leftBarButtonItems.map { $0.map { label($0) ?? "" } })
        r.record(k + ".r", label(nav.rightBarButtonItem))
        r.record(k + ".rs", nav.rightBarButtonItems.map { $0.map { label($0) ?? "" } })
    }
    nav.rightBarButtonItems = [x, y, z]
    nav.rightBarButtonItem = w
    note("replaced")
    nav.rightBarButtonItem = nil
    note("removed")
    nav.leftBarButtonItem = z
    note("left")
}
