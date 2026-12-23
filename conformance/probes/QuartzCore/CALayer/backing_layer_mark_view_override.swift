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

@MainActor
private final class WatchedView: UIView {
    var log: Log?
    override func setNeedsLayout() {
        log?.entries.append("setNeedsLayout")
        super.setNeedsLayout()
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        log?.entries.append("layoutSubviews")
    }
}

@MainActor
func probe_QuartzCore_CALayer_backing_layer_mark_view_override(_ r: Recorder) {
    let log = Log()
    let view = WatchedView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    view.log = log
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(view)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    _ = log.take()
    view.layer.setNeedsLayout()
    r.record("marked", log.take())
    CATransaction.flush()
    r.record("flush", log.take())
}
