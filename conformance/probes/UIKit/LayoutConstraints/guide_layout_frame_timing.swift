// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class PassLog {
    var entries: [String] = []
}

private final class PassView: UIView {
    var label = ""
    var log: PassLog?
    var onLayout: (() -> Void)?
    override func updateConstraints() {
        log?.entries.append("update:" + label)
        super.updateConstraints()
    }
    override func layoutSubviews() {
        log?.entries.append("layout:" + label)
        super.layoutSubviews()
        onLayout?()
    }
}

@MainActor
func probe_UIKit_LayoutConstraints_guide_layout_frame_timing(_ r: Recorder) {
    let root = PassView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let guide = UILayoutGuide()
    root.addLayoutGuide(guide)
    NSLayoutConstraint.activate([
        guide.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 15),
        guide.topAnchor.constraint(equalTo: root.topAnchor, constant: 25),
        guide.widthAnchor.constraint(equalToConstant: 70),
        guide.heightAnchor.constraint(equalToConstant: 80)])
    var inside: [CGRect] = []
    root.onLayout = { inside.append(guide.layoutFrame) }
    r.record("before", guide.layoutFrame)
    root.layoutIfNeeded()
    r.record("inside", inside)
    r.record("after", guide.layoutFrame)
}
