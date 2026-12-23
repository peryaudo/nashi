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
func probe_UIKit_LayoutConstraints_holder_single_view_constraints(_ r: Recorder) {
    let root = stage(100, 100)
    let parent = box(root)
    let a = box(parent)
    let views: [(String, UIView)] = [("root", root), ("parent", parent), ("a", a)]
    let width = a.widthAnchor.constraint(equalToConstant: 20)
    let ratio = a.heightAnchor.constraint(equalTo: a.widthAnchor, multiplier: 2)
    NSLayoutConstraint.activate([width, ratio])
    r.record("width", holders(width, views))
    r.record("ratio", holders(ratio, views))
    let own = root.heightAnchor.constraint(equalToConstant: 100)
    own.isActive = true
    r.record("rootHeight", holders(own, views))
}
