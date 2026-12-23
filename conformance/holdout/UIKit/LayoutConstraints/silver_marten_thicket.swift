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
private func holders(_ c: NSLayoutConstraint, _ views: [(String, UIView)]) -> [String] {
    return views.filter { pair in pair.1.constraints.contains { $0 === c } }.map { $0.0 }
}

@MainActor
func probe_UIKit_LayoutConstraints_silver_marten_thicket(_ r: Recorder) {
    let root = stage(150, 150)
    let outer = box(root)
    let inner = box(outer)
    let peer = box(root)
    let views: [(String, UIView)] = [("root", root), ("outer", outer), ("inner", inner), ("peer", peer)]
    let across = inner.centerXAnchor.constraint(equalTo: peer.centerXAnchor)
    let up = inner.bottomAnchor.constraint(equalTo: outer.bottomAnchor)
    let ratio = peer.widthAnchor.constraint(equalTo: peer.heightAnchor, multiplier: 3)
    NSLayoutConstraint.activate([across, up, ratio, across])
    r.record("across", holders(across, views))
    r.record("up", holders(up, views))
    r.record("ratio", holders(ratio, views))
    r.record("rootCount", root.constraints.count)
    peer.removeFromSuperview()
    r.record("after", [across.isActive, up.isActive, ratio.isActive])
    r.record("remaining", [root.constraints.count, outer.constraints.count, peer.constraints.count])
}
