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
func probe_UIKit_UINavigationController_bar_pop_empty(_ r: Recorder) {
    let bar = UINavigationBar(frame: .zero)
    r.record("emptyPop", bar.popItem(animated: false) == nil)
    recordBar(r, "after", bar)
}
