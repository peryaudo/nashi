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
private func pin(_ view: UIView, _ parent: UIView, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
    NSLayoutConstraint.activate([
        view.leftAnchor.constraint(equalTo: parent.leftAnchor, constant: x),
        view.topAnchor.constraint(equalTo: parent.topAnchor, constant: y),
        view.widthAnchor.constraint(equalToConstant: w),
        view.heightAnchor.constraint(equalToConstant: h)
    ])
}

@MainActor
func probe_UIKit_LayoutConstraints_autoresizing_entries_in_constraints(_ r: Recorder) {
    let root = stage(100, 100)
    let a = UIView(frame: CGRect(x: 10, y: 20, width: 30, height: 40))
    a.autoresizingMask = [.flexibleWidth]
    root.addSubview(a)
    r.record("before", [root.constraints.count, a.constraints.count])
    root.layoutIfNeeded()
    r.record("after", [root.constraints.count, a.constraints.count])
    let b = box(root)
    pin(b, root, 0, 0, 5, 5)
    root.layoutIfNeeded()
    r.record("withExplicit", [root.constraints.count, a.constraints.count, b.constraints.count])
    r.record("frame", a.frame)
}
