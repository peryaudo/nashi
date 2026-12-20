// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func recordBar(_ r: Recorder, _ key: String, _ bar: UINavigationBar) {
    r.record(key + ".itemsNil", bar.items == nil)
    r.record(key + ".items", (bar.items ?? []).map { $0.title ?? "<nil>" })
    r.record(key + ".top", bar.topItem?.title)
    r.record(key + ".back", bar.backItem?.title)
}

@MainActor
func probe_UIKit_UINavigationController_bar_replace_items(_ r: Recorder) {
    let bar = UINavigationBar(frame: .zero)
    let a = UINavigationItem(title: "A")
    let b = UINavigationItem(title: "B")
    bar.items = [a, b]
    recordBar(r, "assigned", bar)
    bar.setItems([b, a], animated: true)
    recordBar(r, "reversed", bar)
    bar.setItems([], animated: false)
    recordBar(r, "empty", bar)
    bar.setItems(nil, animated: false)
    recordBar(r, "nil", bar)
}
