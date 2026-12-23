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
func probe_UIKit_LayoutConstraints_preserved_superview_margins(_ r: Recorder) {
    let parent = stage(200, 200)
    parent.layoutMargins = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
    var children: [UIView] = []
    for inset in [CGFloat(0), 10, 30] {
        let child = UIView(frame: CGRect(x: inset, y: inset, width: 200 - inset * 2, height: 200 - inset * 2))
        child.preservesSuperviewLayoutMargins = true
        parent.addSubview(child)
        children.append(child)
    }
    parent.layoutIfNeeded()
    for child in children { child.layoutIfNeeded() }
    r.record("margins", children.map { values($0.layoutMargins) })
    r.record("guides", children.map { $0.layoutMarginsGuide.layoutFrame })
    r.record("preserves", children.map { $0.preservesSuperviewLayoutMargins })
    parent.setNeedsLayout()
    for child in children { child.setNeedsLayout() }
    parent.layoutIfNeeded()
    for child in children { child.layoutIfNeeded() }
    r.record("marginsSolved", children.map { values($0.layoutMargins) })
    r.record("guidesSolved", children.map { $0.layoutMarginsGuide.layoutFrame })
}
