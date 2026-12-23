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
func probe_UIKit_LayoutConstraints_fitting_size_of_fixed_children(_ r: Recorder) {
    let container = stage(500, 500)
    container.translatesAutoresizingMaskIntoConstraints = false
    let a = box(container)
    let b = box(container)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: container.leftAnchor, constant: 10),
        a.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
        a.widthAnchor.constraint(equalToConstant: 40),
        a.heightAnchor.constraint(equalToConstant: 30),
        a.rightAnchor.constraint(equalTo: b.leftAnchor, constant: -10),
        b.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
        b.widthAnchor.constraint(equalToConstant: 60),
        b.heightAnchor.constraint(equalToConstant: 20),
        b.rightAnchor.constraint(equalTo: container.rightAnchor, constant: -10),
        a.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10)])
    for (key, target) in [("compressed", UIView.layoutFittingCompressedSize),
                          ("expanded", UIView.layoutFittingExpandedSize)] {
        let size = container.systemLayoutSizeFitting(target)
        r.record(key, [Double(size.width), Double(size.height)])
    }
    r.record("frame", container.frame)
    r.record("children", [a.frame, b.frame])
}
