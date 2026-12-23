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
func probe_UIKit_LayoutConstraints_repeated_factory_calls(_ r: Recorder) {
    let root = stage(100, 100)
    let a = box(root)
    let one = a.topAnchor.constraint(equalTo: root.topAnchor, constant: 4)
    let two = a.topAnchor.constraint(equalTo: root.topAnchor, constant: 4)
    r.record("same", one === two)
    r.record("equal", one.isEqual(two))
    r.record("set", Set([one, two]).count)
    r.record("selfEqual", one == one)
}
