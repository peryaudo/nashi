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
func probe_UIKit_LayoutConstraints_tawny_fulmar_headland(_ r: Recorder) {
    let root = stage(270, 270)
    var views: [UIView] = []
    for (i, wish) in [CGFloat(5), 66, 240].enumerated() {
        let v = box(root)
        let middle = v.topAnchor.constraint(equalTo: root.topAnchor, constant: wish)
        middle.priority = UILayoutPriority(900)
        NSLayoutConstraint.activate([middle,
            v.topAnchor.constraint(greaterThanOrEqualTo: root.topAnchor, constant: 25),
            v.bottomAnchor.constraint(lessThanOrEqualTo: root.bottomAnchor, constant: -100),
            v.heightAnchor.constraint(equalToConstant: 15),
            v.leftAnchor.constraint(equalTo: root.leftAnchor, constant: CGFloat(i * 30)),
            v.widthAnchor.constraint(equalToConstant: 15)])
        views.append(v)
    }
    root.layoutIfNeeded()
    r.record("frames", views.map { $0.frame })
}
