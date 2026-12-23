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
func probe_UIKit_LayoutConstraints_compression_decides_horizontal_shrink(_ r: Recorder) {
    var result: [[CGRect]] = []
    let changes: [(Float, Float)] = [(750, 751), (751, 750)]
    for change in changes {
        let root = stage(90, 50)
        let a = sized(root, 60, 20)
        let b = sized(root, 80, 20)
        a.setContentCompressionResistancePriority(UILayoutPriority(change.0), for: .horizontal)
        b.setContentCompressionResistancePriority(UILayoutPriority(change.1), for: .horizontal)
        NSLayoutConstraint.activate([
            a.leftAnchor.constraint(equalTo: root.leftAnchor),
            b.leftAnchor.constraint(equalTo: a.rightAnchor),
            b.rightAnchor.constraint(equalTo: root.rightAnchor),
            a.topAnchor.constraint(equalTo: root.topAnchor),
            b.topAnchor.constraint(equalTo: root.topAnchor)])
        root.layoutIfNeeded()
        result.append([a.frame, b.frame])
    }
    r.record("frames", result)
}
