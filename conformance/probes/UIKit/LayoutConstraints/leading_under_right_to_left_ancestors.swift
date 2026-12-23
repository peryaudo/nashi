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
func probe_UIKit_LayoutConstraints_leading_under_right_to_left_ancestors(_ r: Recorder) {
    let root = stage(300, 200)
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 50))
    parent.semanticContentAttribute = .forceRightToLeft
    root.addSubview(parent)
    let a = box(parent)
    let b = box(parent)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: parent.leftAnchor, constant: 120),
        a.widthAnchor.constraint(equalToConstant: 40),
        a.topAnchor.constraint(equalTo: parent.topAnchor),
        a.heightAnchor.constraint(equalToConstant: 10),
        b.leadingAnchor.constraint(equalTo: a.trailingAnchor, constant: 10),
        b.widthAnchor.constraint(equalToConstant: 30),
        b.topAnchor.constraint(equalTo: a.topAnchor),
        b.heightAnchor.constraint(equalToConstant: 10)])
    let grand = UIView(frame: CGRect(x: 0, y: 100, width: 300, height: 50))
    grand.semanticContentAttribute = .forceRightToLeft
    root.addSubview(grand)
    let middle = UIView(frame: CGRect(x: 20, y: 0, width: 260, height: 50))
    middle.semanticContentAttribute = .forceLeftToRight
    grand.addSubview(middle)
    let c = box(middle)
    NSLayoutConstraint.activate([
        c.leadingAnchor.constraint(equalTo: grand.leadingAnchor, constant: 35),
        c.widthAnchor.constraint(equalToConstant: 50),
        c.topAnchor.constraint(equalTo: grand.topAnchor),
        c.heightAnchor.constraint(equalToConstant: 10)])
    root.layoutIfNeeded()
    r.record("siblings", [a.frame, b.frame])
    r.record("acrossGrandparent", c.frame)
}
