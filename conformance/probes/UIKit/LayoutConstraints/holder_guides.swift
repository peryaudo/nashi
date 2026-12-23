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
func probe_UIKit_LayoutConstraints_holder_guides(_ r: Recorder) {
    let root = stage(100, 100)
    let parent = box(root)
    let first = UILayoutGuide()
    let second = UILayoutGuide()
    parent.addLayoutGuide(first)
    parent.addLayoutGuide(second)
    let child = box(parent)
    let views: [(String, UIView)] = [("root", root), ("parent", parent), ("child", child)]
    let own = first.topAnchor.constraint(equalTo: parent.topAnchor)
    let guides = first.widthAnchor.constraint(equalTo: second.widthAnchor)
    let above = first.leftAnchor.constraint(equalTo: root.leftAnchor)
    let size = first.heightAnchor.constraint(equalToConstant: 8)
    let view = child.topAnchor.constraint(equalTo: first.bottomAnchor)
    NSLayoutConstraint.activate([own, guides, above, size, view])
    r.record("guideOwner", holders(own, views))
    r.record("twoGuides", holders(guides, views))
    r.record("guideAbove", holders(above, views))
    r.record("guideSize", holders(size, views))
    r.record("childGuide", holders(view, views))
}
