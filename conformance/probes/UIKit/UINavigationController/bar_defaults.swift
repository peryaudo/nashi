// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private func rectValues(_ rect: CGRect) -> [Double] {
    [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
}
private func edgeValues(_ insets: UIEdgeInsets) -> [Double] {
    [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
}

@MainActor
private func recordBar(_ r: Recorder, _ key: String, _ bar: UINavigationBar) {
    r.record(key + ".itemsNil", bar.items == nil)
    r.record(key + ".items", (bar.items ?? []).map { $0.title ?? "<nil>" })
    r.record(key + ".top", bar.topItem?.title)
    r.record(key + ".back", bar.backItem?.title)
}

@MainActor
func probe_UIKit_UINavigationController_bar_defaults(_ r: Recorder) {
    let bar = UINavigationBar(frame: .zero)
    recordBar(r, "initial", bar)
    r.record("large", bar.prefersLargeTitles)
    r.record("frame", rectValues(bar.frame))
}
