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
func probe_UIKit_LayoutConstraints_left_and_right_under_right_to_left(_ r: Recorder) {
    let root = stage(300, 100)
    root.semanticContentAttribute = .forceRightToLeft
    let a = box(root)
    a.semanticContentAttribute = .forceRightToLeft
    let b = box(root)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 20),
        a.widthAnchor.constraint(equalToConstant: 50),
        a.topAnchor.constraint(equalTo: root.topAnchor),
        a.heightAnchor.constraint(equalToConstant: 10),
        b.rightAnchor.constraint(equalTo: root.rightAnchor, constant: -15),
        b.leftAnchor.constraint(equalTo: a.rightAnchor, constant: 5),
        b.topAnchor.constraint(equalTo: root.topAnchor),
        b.heightAnchor.constraint(equalToConstant: 10)])
    root.layoutIfNeeded()
    r.record("a", a.frame)
    r.record("b", b.frame)
}
