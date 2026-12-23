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
    func scenario(_ key: String, _ window: UIWindow?) {
        let root = stage(300, 300)
        if let window {
            root.frame.origin = CGPoint(x: 20, y: 200)
            window.addSubview(root)
        }
        let a = sized(root, 40, 20)
        NSLayoutConstraint.activate([
            a.leftAnchor.constraint(equalTo: root.leftAnchor),
            a.topAnchor.constraint(equalTo: root.topAnchor)])
        root.layoutIfNeeded()
        r.record(key + "first", a.frame)
        a.content = CGSize(width: 90, height: 55)
        root.layoutIfNeeded()
        r.record(key + "withoutInvalidation", a.frame)
        a.invalidateIntrinsicContentSize()
        r.record(key + "invalidated", a.frame)
        root.layoutIfNeeded()
        r.record(key + "laidOut", a.frame)
        root.setNeedsLayout()
        root.layoutIfNeeded()
        r.record(key + "dirtied", a.frame)
    }
    scenario("", nil)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    defer { window.isHidden = true }
    window.isHidden = false
    scenario("window_", window)
}
