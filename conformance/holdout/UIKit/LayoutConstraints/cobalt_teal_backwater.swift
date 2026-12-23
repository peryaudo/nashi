// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SizedView: UIView {
    var content = CGSize(width: 40, height: 20)
    override var intrinsicContentSize: CGSize { content }
}

@MainActor
private func sized(_ parent: UIView, _ width: CGFloat, _ height: CGFloat) -> SizedView {
    let view = SizedView(frame: .zero)
    view.content = CGSize(width: width, height: height)
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
}

@MainActor
private func stage(_ width: CGFloat, _ height: CGFloat) -> UIView {
    return UIView(frame: CGRect(x: 0, y: 0, width: width, height: height))
}

@MainActor
func probe_UIKit_LayoutConstraints_cobalt_teal_backwater(_ r: Recorder) {
    let root = stage(240, 60)
    let a = sized(root, 30, 12)
    let b = sized(root, 50, 18)
    let c = sized(root, 40, 14)
    a.setContentHuggingPriority(UILayoutPriority(400), for: .horizontal)
    b.setContentHuggingPriority(UILayoutPriority(300), for: .horizontal)
    c.setContentHuggingPriority(UILayoutPriority(350), for: .horizontal)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor),
        b.leftAnchor.constraint(equalTo: a.rightAnchor),
        c.leftAnchor.constraint(equalTo: b.rightAnchor),
        c.rightAnchor.constraint(equalTo: root.rightAnchor),
        a.topAnchor.constraint(equalTo: root.topAnchor),
        b.topAnchor.constraint(equalTo: root.topAnchor),
        c.topAnchor.constraint(equalTo: root.topAnchor)])
    root.layoutIfNeeded()
    r.record("wide", [a.frame, b.frame, c.frame])
    a.setContentCompressionResistancePriority(UILayoutPriority(700), for: .horizontal)
    b.setContentCompressionResistancePriority(UILayoutPriority(800), for: .horizontal)
    root.frame = CGRect(x: 0, y: 0, width: 95, height: 60)
    root.layoutIfNeeded()
    r.record("narrow", [a.frame, b.frame, c.frame])
}
