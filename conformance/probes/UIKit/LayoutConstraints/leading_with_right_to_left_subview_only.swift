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
func probe_UIKit_LayoutConstraints_leading_with_right_to_left_subview_only(_ r: Recorder) {
    let root = stage(300, 100)
    let a = box(root)
    a.semanticContentAttribute = .forceRightToLeft
    NSLayoutConstraint.activate([
        a.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 20),
        a.widthAnchor.constraint(equalToConstant: 50),
        a.topAnchor.constraint(equalTo: root.topAnchor),
        a.heightAnchor.constraint(equalToConstant: 10)])
    let b = box(root)
    NSLayoutConstraint.activate([
        b.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -30),
        b.widthAnchor.constraint(equalToConstant: 40),
        b.topAnchor.constraint(equalTo: a.bottomAnchor),
        b.heightAnchor.constraint(equalToConstant: 10)])
    root.layoutIfNeeded()
    r.record("a", a.frame)
    r.record("b", b.frame)
}
