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
    var owned: [UIView] = []
    for own in [CGFloat(4), 15] {
        let holder = stage(200, 200)
        holder.layoutMargins = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        let child = UIView(frame: CGRect(x: 10, y: 10, width: 180, height: 180))
        child.layoutMargins = UIEdgeInsets(top: own, left: own, bottom: own, right: own)
        child.preservesSuperviewLayoutMargins = true
        holder.addSubview(child)
        holder.setNeedsLayout()
        child.setNeedsLayout()
        holder.layoutIfNeeded()
        child.layoutIfNeeded()
        owned.append(child)
        r.record("own\(Int(own))", values(child.layoutMargins))
        r.record("ownGuide\(Int(own))", child.layoutMarginsGuide.layoutFrame)
        child.setNeedsLayout()
        child.layoutIfNeeded()
        r.record("ownGuideSolved\(Int(own))", child.layoutMarginsGuide.layoutFrame)
    }
}
