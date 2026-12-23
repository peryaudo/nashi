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
private func values(_ insets: UIEdgeInsets) -> [Double] {
    return [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
}

@MainActor
func probe_UIKit_LayoutConstraints_margins_of_detached_views(_ r: Recorder) {
    let view = stage(100, 80)
    let child = UIView(frame: CGRect(x: 5, y: 5, width: 50, height: 40))
    view.addSubview(child)
    view.layoutIfNeeded()
    r.record("margins", values(view.layoutMargins))
    r.record("guide", view.layoutMarginsGuide.layoutFrame)
    r.record("childMargins", values(child.layoutMargins))
    r.record("childGuide", child.layoutMarginsGuide.layoutFrame)
    r.record("preserves", view.preservesSuperviewLayoutMargins)
    r.record("insetsFromSafeArea", view.insetsLayoutMarginsFromSafeArea)
    view.setNeedsLayout()
    child.setNeedsLayout()
    view.layoutIfNeeded()
    child.layoutIfNeeded()
    r.record("guideSolved", view.layoutMarginsGuide.layoutFrame)
    r.record("childGuideSolved", child.layoutMarginsGuide.layoutFrame)
}
