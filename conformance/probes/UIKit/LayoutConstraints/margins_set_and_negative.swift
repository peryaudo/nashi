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
func probe_UIKit_LayoutConstraints_margins_set_and_negative(_ r: Recorder) {
    let view = stage(100, 80)
    view.layoutMargins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    view.layoutIfNeeded()
    r.record("set", values(view.layoutMargins))
    r.record("guide", view.layoutMarginsGuide.layoutFrame)
    view.setNeedsLayout()
    view.layoutIfNeeded()
    r.record("guideSolved", view.layoutMarginsGuide.layoutFrame)
    view.layoutMargins = UIEdgeInsets(top: -5, left: -6, bottom: -7, right: -8)
    view.setNeedsLayout()
    view.layoutIfNeeded()
    r.record("negative", values(view.layoutMargins))
    r.record("negativeGuide", view.layoutMarginsGuide.layoutFrame)
    view.layoutMargins = .zero
    view.setNeedsLayout()
    view.layoutIfNeeded()
    r.record("zero", values(view.layoutMargins))
    r.record("zeroGuide", view.layoutMarginsGuide.layoutFrame)
}
