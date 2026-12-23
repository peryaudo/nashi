// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func box(_ parent: UIView) -> UIView {
    let view = UIView()
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
}

@MainActor
private func stage(_ width: CGFloat, _ height: CGFloat) -> UIView {
    return UIView(frame: CGRect(x: 0, y: 0, width: width, height: height))
}

@MainActor
private func holders(_ c: NSLayoutConstraint, _ views: [(String, UIView)]) -> [String] {
    return views.filter { pair in pair.1.constraints.contains { $0 === c } }.map { $0.0 }
}

@MainActor
func probe_UIKit_LayoutConstraints_holder_siblings_and_parent(_ r: Recorder) {
    let root = stage(100, 100)
    let parent = box(root)
    let a = box(parent)
    let b = box(parent)
    let views: [(String, UIView)] = [("root", root), ("parent", parent), ("a", a), ("b", b)]
    let siblings = a.rightAnchor.constraint(equalTo: b.leftAnchor)
    let child = a.topAnchor.constraint(equalTo: parent.topAnchor)
    let reversed = parent.bottomAnchor.constraint(equalTo: b.bottomAnchor)
    NSLayoutConstraint.activate([siblings, child, reversed])
    r.record("siblings", holders(siblings, views))
    r.record("childParent", holders(child, views))
    r.record("parentChild", holders(reversed, views))
}
