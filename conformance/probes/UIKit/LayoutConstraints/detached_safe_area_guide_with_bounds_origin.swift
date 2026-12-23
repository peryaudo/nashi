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
func probe_UIKit_LayoutConstraints_detached_safe_area_guide_with_bounds_origin(_ r: Recorder) {
    let view = stage(120, 90)
    view.bounds.origin = CGPoint(x: 7, y: -11)
    view.layoutIfNeeded()
    r.record("safe", view.safeAreaLayoutGuide.layoutFrame)
    r.record("margins", view.layoutMarginsGuide.layoutFrame)
    r.record("insets", values(view.safeAreaInsets))
}
