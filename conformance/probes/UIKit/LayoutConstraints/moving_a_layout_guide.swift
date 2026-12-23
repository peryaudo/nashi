// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func stage(_ width: CGFloat, _ height: CGFloat) -> UIView {
    return UIView(frame: CGRect(x: 0, y: 0, width: width, height: height))
}

@MainActor
func probe_UIKit_LayoutConstraints_moving_a_layout_guide(_ r: Recorder) {
    let first = stage(100, 100)
    let second = stage(100, 100)
    let guide = UILayoutGuide()
    first.addLayoutGuide(guide)
    r.record("initialOwner", guide.owningView === first)
    second.addLayoutGuide(guide)
    r.record("owner", [guide.owningView === first, guide.owningView === second])
    r.record("lists", [first.layoutGuides.contains { $0 === guide }, second.layoutGuides.contains { $0 === guide }])
}
