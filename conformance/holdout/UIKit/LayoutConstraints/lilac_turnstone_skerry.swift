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
func probe_UIKit_LayoutConstraints_lilac_turnstone_skerry(_ r: Recorder) {
    let view = stage(70, 60)
    let one = UILayoutGuide()
    one.identifier = "solo"
    view.addLayoutGuide(one)
    let c = one.heightAnchor.constraint(equalToConstant: 6)
    c.isActive = true
    view.removeLayoutGuide(one)
    r.record("after", [c.isActive, one.owningView == nil])
    view.addLayoutGuide(one)
    r.record("readded", [c.isActive, one.owningView === view])
    r.record("identifiers", view.layoutGuides.map { $0.identifier })
}
