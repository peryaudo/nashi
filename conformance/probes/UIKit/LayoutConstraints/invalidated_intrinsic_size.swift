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
func probe_UIKit_LayoutConstraints_invalidated_intrinsic_size(_ r: Recorder) {
    let root = stage(300, 300)
    let a = sized(root, 40, 20)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor),
        a.topAnchor.constraint(equalTo: root.topAnchor)])
    root.layoutIfNeeded()
    r.record("first", a.frame)
    a.content = CGSize(width: 90, height: 55)
    root.layoutIfNeeded()
    r.record("withoutInvalidation", a.frame)
    a.invalidateIntrinsicContentSize()
    r.record("invalidated", a.frame)
    root.layoutIfNeeded()
    r.record("laidOut", a.frame)
}
