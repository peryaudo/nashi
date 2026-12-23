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
func probe_UIKit_LayoutConstraints_required_size_against_intrinsic_size(_ r: Recorder) {
    let root = stage(300, 300)
    let larger = sized(root, 50, 50)
    let smaller = sized(root, 50, 50)
    NSLayoutConstraint.activate([
        larger.leftAnchor.constraint(equalTo: root.leftAnchor),
        larger.topAnchor.constraint(equalTo: root.topAnchor),
        larger.widthAnchor.constraint(equalToConstant: 120),
        larger.heightAnchor.constraint(equalToConstant: 110),
        smaller.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 150),
        smaller.topAnchor.constraint(equalTo: root.topAnchor),
        smaller.widthAnchor.constraint(equalToConstant: 20),
        smaller.heightAnchor.constraint(equalToConstant: 15)])
    root.layoutIfNeeded()
    r.record("larger", larger.frame)
    r.record("smaller", smaller.frame)
}
