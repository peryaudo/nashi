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
func probe_UIKit_LayoutConstraints_optional_width_against_intrinsic_priorities(_ r: Recorder) {
    let root = stage(400, 300)
    var views: [UIView] = []
    let cases: [(CGFloat, Float)] = [(150, 249), (150, 251), (20, 749), (20, 751)]
    for (i, pair) in cases.enumerated() {
        let v = sized(root, 60, 10)
        let width = v.widthAnchor.constraint(equalToConstant: pair.0)
        width.priority = UILayoutPriority(pair.1)
        NSLayoutConstraint.activate([width,
            v.leftAnchor.constraint(equalTo: root.leftAnchor),
            v.topAnchor.constraint(equalTo: root.topAnchor, constant: CGFloat(i * 20))])
        views.append(v)
    }
    root.layoutIfNeeded()
    r.record("frames", views.map { $0.frame })
}
