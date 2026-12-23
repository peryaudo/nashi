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
func probe_UIKit_LayoutConstraints_crimson_dunlin_saltings(_ r: Recorder) {
    let root = stage(320, 200)
    let a = sized(root, 33, UIView.noIntrinsicMetric)
    let b = sized(root, 120, 48)
    NSLayoutConstraint.activate([
        a.rightAnchor.constraint(equalTo: root.rightAnchor, constant: -4),
        a.topAnchor.constraint(equalTo: root.topAnchor, constant: 6),
        a.heightAnchor.constraint(equalToConstant: 17),
        b.centerXAnchor.constraint(equalTo: root.centerXAnchor),
        b.centerYAnchor.constraint(equalTo: root.centerYAnchor)])
    let narrow = b.widthAnchor.constraint(lessThanOrEqualToConstant: 70)
    narrow.priority = UILayoutPriority(760)
    narrow.isActive = true
    root.layoutIfNeeded()
    r.record("a", a.frame)
    r.record("b", b.frame)
    narrow.priority = UILayoutPriority(740)
    root.layoutIfNeeded()
    r.record("weaker", b.frame)
}
