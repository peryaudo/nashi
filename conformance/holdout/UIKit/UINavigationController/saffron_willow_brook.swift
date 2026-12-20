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
func probe_UIKit_UINavigationController_saffron_willow_brook(_ r: Recorder) {
    let bar = UINavigationBar(frame: .zero)
    let a = UINavigationItem(title: "West")
    let b = UINavigationItem(title: "East")
    let c = UINavigationItem(title: "North")
    bar.items = [a, b, c]
    recordBar(r, "assigned", bar)
    bar.setItems([c, b], animated: true)
    recordBar(r, "reversed", bar)
    bar.setItems([], animated: false)
    recordBar(r, "empty", bar)
    bar.setItems(nil, animated: false)
    recordBar(r, "nil", bar)
}
