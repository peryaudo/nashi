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
func probe_UIKit_LayoutConstraints_umber_kestrel_hedgerow(_ r: Recorder) {
    let parent = stage(160, 160)
    parent.layoutMargins = UIEdgeInsets(top: 30, left: 12, bottom: 4, right: 18)
    let child = UIView(frame: CGRect(x: 5, y: 7, width: 140, height: 150))
    child.layoutMargins = UIEdgeInsets(top: 9, left: 9, bottom: 9, right: 9)
    parent.addSubview(child)
    parent.layoutIfNeeded()
    r.record("off", values(child.layoutMargins))
    child.preservesSuperviewLayoutMargins = true
    child.setNeedsLayout()
    parent.layoutIfNeeded()
    r.record("on", values(child.layoutMargins))
    r.record("guide", child.layoutMarginsGuide.layoutFrame)
    child.setNeedsLayout()
    child.layoutIfNeeded()
    r.record("guideSolved", child.layoutMarginsGuide.layoutFrame)
}
