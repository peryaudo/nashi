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
private final class CountingView: UIView {
    var calls: Counter?
    override func layoutSubviews() {
        super.layoutSubviews()
        calls?.count += 1
    }
}

@MainActor
func probe_QuartzCore_CALayer_view_layer_bounds_set_directly(_ r: Recorder) {
    let calls = Counter()
    let view = CountingView(frame: CGRect(x: 10, y: 10, width: 20, height: 20))
    view.calls = calls
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(view)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    calls.count = 0
    view.layer.bounds = CGRect(x: 0, y: 0, width: 40, height: 30)
    r.record("needsLayout", view.layer.needsLayout())
    r.record("beforeFlush", calls.count)
    CATransaction.flush()
    r.record("afterFlush", calls.count)
}
