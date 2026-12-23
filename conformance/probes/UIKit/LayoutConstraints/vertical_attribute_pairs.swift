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
func probe_UIKit_LayoutConstraints_vertical_attribute_pairs(_ r: Recorder) {
    let root = stage(300, 300)
    var views: [UIView] = []
    for _ in 0..<5 {
        let v = box(root)
        NSLayoutConstraint.activate([
            v.leftAnchor.constraint(equalTo: root.leftAnchor, constant: CGFloat(views.count * 20)),
            v.widthAnchor.constraint(equalToConstant: 10)])
        views.append(v)
    }
    NSLayoutConstraint.activate([
        views[0].topAnchor.constraint(equalTo: root.topAnchor, constant: 12),
        views[0].heightAnchor.constraint(equalToConstant: 40),
        views[1].bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -14),
        views[1].heightAnchor.constraint(equalToConstant: 50),
        views[2].topAnchor.constraint(equalTo: root.topAnchor, constant: 16),
        views[2].bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -18),
        views[3].centerYAnchor.constraint(equalTo: root.centerYAnchor, constant: 30),
        views[3].heightAnchor.constraint(equalToConstant: 60),
        views[4].topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
        views[4].centerYAnchor.constraint(equalTo: root.topAnchor, constant: 100)])
    root.layoutIfNeeded()
    r.record("frames", views.map { $0.frame })
}
