// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Log: @unchecked Sendable {
    var entries: [String] = []
    func take() -> [String] {
        defer { entries = [] }
        return entries
    }
}

private final class WatchedLayer: CALayer {
    var log: Log?
    override func layoutSublayers() {
        super.layoutSublayers()
        log?.entries.append("layoutSublayers")
    }
}

@MainActor
func probe_QuartzCore_CALayer_frameless_layer_added_layout(_ r: Recorder) {
    let log = Log()
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    let layer = WatchedLayer()
    layer.log = log
    window.layer.addSublayer(layer)
    r.record("added", log.take())
    r.record("needsLayout", layer.needsLayout())
    CATransaction.flush()
    r.record("flush", log.take())
}
