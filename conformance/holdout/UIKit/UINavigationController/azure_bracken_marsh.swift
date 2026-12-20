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
func probe_UIKit_UINavigationController_azure_bracken_marsh(_ r: Recorder) {
    let bar = UINavigationBar(frame: .zero)
    let a = UINavigationItem(title: "Left")
    let b = UINavigationItem(title: "Right")
    bar.pushItem(a, animated: false)
    recordBar(r, "one", bar)
    bar.pushItem(b, animated: false)
    recordBar(r, "two", bar)
    r.record("removed", bar.popItem(animated: false) === b)
    recordBar(r, "after", bar)
}
