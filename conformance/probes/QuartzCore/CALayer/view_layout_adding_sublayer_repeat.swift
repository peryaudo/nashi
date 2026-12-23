// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Counter: @unchecked Sendable {
    var count = 0
}

@MainActor
private final class ChangingView: UIView {
    var calls: Counter?
    override func layoutSubviews() {
        super.layoutSubviews()
        guard let calls else { return }
        calls.count += 1
        guard calls.count <= 4 else { return }
        let child = CALayer()
        layer.addSublayer(child)
        child.removeFromSuperlayer()
    }
}

@MainActor
func probe_QuartzCore_CALayer_view_layout_adding_sublayer_repeat(_ r: Recorder) {
    let calls = Counter()
    let view = ChangingView(frame: CGRect(x: 10, y: 10, width: 20, height: 20))
    view.calls = calls
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(view)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    calls.count = 0
    view.layer.setNeedsLayout()
    CATransaction.flush()
    r.record("firstCalls", calls.count)
    r.record("firstNeedsLayout", view.layer.needsLayout())
    CATransaction.flush()
    r.record("secondCalls", calls.count)
    r.record("secondNeedsLayout", view.layer.needsLayout())
}
