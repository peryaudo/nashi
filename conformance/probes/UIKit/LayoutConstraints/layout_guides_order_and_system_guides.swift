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
func probe_UIKit_LayoutConstraints_layout_guides_order_and_system_guides(_ r: Recorder) {
    let view = stage(100, 100)
    r.record("initial", view.layoutGuides.count)
    let one = UILayoutGuide()
    let two = UILayoutGuide()
    one.identifier = "one"
    two.identifier = "two"
    view.addLayoutGuide(two)
    view.addLayoutGuide(one)
    r.record("order", view.layoutGuides.map { $0.identifier })
    let fresh = UILayoutGuide()
    r.record("freshIdentifier", fresh.identifier)
    r.record("freshOwner", fresh.owningView == nil)
    let safe = view.safeAreaLayoutGuide
    r.record("afterSafe", view.layoutGuides.count)
    let margins = view.layoutMarginsGuide
    r.record("afterMargins", view.layoutGuides.count)
    r.record("safeIdentifier", safe.identifier)
    r.record("marginsIdentifier", margins.identifier)
    r.record("owners", [safe.owningView === view, margins.owningView === view])
    r.record("sameObject", [view.safeAreaLayoutGuide === safe, view.layoutMarginsGuide === margins])
}
