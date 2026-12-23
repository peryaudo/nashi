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
func probe_UIKit_LayoutConstraints_intrinsic_no_metric_dimension(_ r: Recorder) {
    let root = stage(300, 300)
    let a = sized(root, UIView.noIntrinsicMetric, 25)
    let b = sized(root, 45, UIView.noIntrinsicMetric)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor),
        a.rightAnchor.constraint(equalTo: root.rightAnchor, constant: -100),
        a.topAnchor.constraint(equalTo: root.topAnchor),
        b.leftAnchor.constraint(equalTo: root.leftAnchor),
        b.topAnchor.constraint(equalTo: a.bottomAnchor),
        b.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -100)])
    root.layoutIfNeeded()
    r.record("a", a.frame)
    r.record("b", b.frame)
}
