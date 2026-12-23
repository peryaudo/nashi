// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Counter: @unchecked Sendable {
    var count = 0
}

private final class ChangingLayer: CALayer {
    var calls: Counter?
    override func layoutSublayers() {
        super.layoutSublayers()
        guard let calls else { return }
        calls.count += 1
        guard calls.count <= 4 else { return }
        let child = CALayer()
        self.addSublayer(child)
        child.removeFromSuperlayer()
    }
}

@MainActor
func probe_QuartzCore_CALayer_layout_adding_own_sublayer_repeat(_ r: Recorder) {
    let calls = Counter()
    let layer = ChangingLayer()
    layer.calls = calls
    layer.frame = CGRect(x: 10, y: 10, width: 20, height: 20)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.layer.addSublayer(layer)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    calls.count = 0
    layer.setNeedsLayout()
    CATransaction.flush()
    r.record("firstCalls", calls.count)
    r.record("firstNeedsLayout", layer.needsLayout())
    CATransaction.flush()
    r.record("secondCalls", calls.count)
    r.record("secondNeedsLayout", layer.needsLayout())
}
