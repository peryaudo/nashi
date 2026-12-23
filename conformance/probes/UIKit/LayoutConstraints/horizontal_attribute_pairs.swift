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
func probe_UIKit_LayoutConstraints_horizontal_attribute_pairs(_ r: Recorder) {
    let root = stage(300, 300)
    var views: [UIView] = []
    for _ in 0..<5 {
        let v = box(root)
        NSLayoutConstraint.activate([
            v.topAnchor.constraint(equalTo: root.topAnchor, constant: CGFloat(views.count * 20)),
            v.heightAnchor.constraint(equalToConstant: 10)])
        views.append(v)
    }
    NSLayoutConstraint.activate([
        views[0].leftAnchor.constraint(equalTo: root.leftAnchor, constant: 12),
        views[0].widthAnchor.constraint(equalToConstant: 40),
        views[1].rightAnchor.constraint(equalTo: root.rightAnchor, constant: -14),
        views[1].widthAnchor.constraint(equalToConstant: 50),
        views[2].leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 16),
        views[2].trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -18),
        views[3].centerXAnchor.constraint(equalTo: root.centerXAnchor, constant: 30),
        views[3].widthAnchor.constraint(equalToConstant: 60),
        views[4].leftAnchor.constraint(equalTo: root.leftAnchor, constant: 20),
        views[4].centerXAnchor.constraint(equalTo: root.leftAnchor, constant: 100)])
    root.layoutIfNeeded()
    r.record("frames", views.map { $0.frame })
}
