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
private func box(_ parent: UIView) -> UIView {
    let view = UIView()
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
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
func probe_UIKit_LayoutConstraints_golden_pipit_upland(_ r: Recorder) {
    let root = stage(200, 200)
    let a = sized(root, 25, 35)
    let b = box(root)
    NSLayoutConstraint.activate([
        a.rightAnchor.constraint(equalTo: root.rightAnchor),
        a.bottomAnchor.constraint(equalTo: root.bottomAnchor),
        b.rightAnchor.constraint(equalTo: a.leftAnchor),
        b.bottomAnchor.constraint(equalTo: a.topAnchor),
        b.widthAnchor.constraint(equalTo: a.widthAnchor),
        b.heightAnchor.constraint(equalTo: a.heightAnchor)])
    root.layoutIfNeeded()
    r.record("first", [a.frame, b.frame])
    a.content = CGSize(width: 75, height: 15)
    a.invalidateIntrinsicContentSize()
    root.layoutIfNeeded()
    r.record("second", [a.frame, b.frame])
}
