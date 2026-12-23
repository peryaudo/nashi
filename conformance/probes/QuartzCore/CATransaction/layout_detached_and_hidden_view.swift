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
    var label = ""
    override func layoutSublayers() {
        super.layoutSublayers()
        log?.entries.append("layoutSublayers " + label)
    }
    override func display() {
        log?.entries.append("display " + label)
    }
}

@MainActor
private final class WatchedView: UIView {
    var log: Log?
    var label = ""
    override func layoutSubviews() {
        super.layoutSubviews()
        log?.entries.append("layoutSubviews " + label)
    }
    override func draw(_ rect: CGRect) {
        log?.entries.append("draw " + label)
    }
}

@MainActor
private func watchedView(_ log: Log, _ tag: String, _ frame: CGRect) -> WatchedView {
    let view = WatchedView(frame: frame)
    view.log = log
    view.label = tag
    return view
}

@MainActor
func probe_QuartzCore_CATransaction_layout_detached_and_hidden_view(_ r: Recorder) {
    let log = Log()
    let detached = watchedView(log, "detached", CGRect(x: 0, y: 0, width: 20, height: 20))
    let hidden = watchedView(log, "hidden", CGRect(x: 0, y: 0, width: 20, height: 20))
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(hidden)
    CATransaction.flush()
    _ = log.take()
    detached.setNeedsLayout()
    detached.setNeedsDisplay()
    hidden.setNeedsLayout()
    hidden.setNeedsDisplay()
    r.record("marked", log.take())
    CATransaction.flush()
    r.record("flush", log.take())
    ProbeRunLoop.run(for: 0.05)
    r.record("turn", log.take())
    withExtendedLifetime((window, detached)) {}
}
