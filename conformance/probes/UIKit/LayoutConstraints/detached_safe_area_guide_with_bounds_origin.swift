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
    view.setNeedsLayout()
    view.layoutIfNeeded()
    r.record("safeSolved", view.safeAreaLayoutGuide.layoutFrame)
    r.record("marginsSolved", view.layoutMarginsGuide.layoutFrame)
    var pinned: [UIView] = []
    for guide in [view.safeAreaLayoutGuide, view.layoutMarginsGuide] {
        let child = UIView()
        child.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(child)
        NSLayoutConstraint.activate([
            child.leftAnchor.constraint(equalTo: guide.leftAnchor),
            child.topAnchor.constraint(equalTo: guide.topAnchor),
            child.rightAnchor.constraint(equalTo: guide.rightAnchor),
            child.bottomAnchor.constraint(equalTo: guide.bottomAnchor)])
        pinned.append(child)
    }
    view.layoutIfNeeded()
    r.record("pinned", pinned.map { $0.frame })
    r.record("safeConstrained", view.safeAreaLayoutGuide.layoutFrame)
    r.record("marginsConstrained", view.layoutMarginsGuide.layoutFrame)
}
