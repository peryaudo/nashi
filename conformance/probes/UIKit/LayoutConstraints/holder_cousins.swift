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
func probe_UIKit_LayoutConstraints_holder_cousins(_ r: Recorder) {
    let root = stage(100, 100)
    let top = box(root)
    let left = box(top)
    let right = box(top)
    let a = box(left)
    let b = box(right)
    let deep = box(a)
    let views: [(String, UIView)] = [("root", root), ("top", top), ("left", left), ("right", right),
                                     ("a", a), ("b", b), ("deep", deep)]
    let cousins = a.widthAnchor.constraint(equalTo: b.widthAnchor)
    let uneven = deep.topAnchor.constraint(equalTo: b.topAnchor)
    let grandparent = deep.leftAnchor.constraint(equalTo: top.leftAnchor)
    NSLayoutConstraint.activate([cousins, uneven, grandparent])
    r.record("cousins", holders(cousins, views))
    r.record("uneven", holders(uneven, views))
    r.record("grandparent", holders(grandparent, views))
}
