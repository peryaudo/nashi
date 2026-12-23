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

private final class LoggingLayer: CALayer {
    var log: Log?
    override func layoutSublayers() {
        log?.entries.append("layoutSublayers begin")
        super.layoutSublayers()
        log?.entries.append("layoutSublayers end")
    }
}

@MainActor
private final class LoggingView: UIView {
    var log: Log?
    override class var layerClass: AnyClass { LoggingLayer.self }
    override func layoutSubviews() {
        super.layoutSubviews()
        log?.entries.append("layoutSubviews")
    }
}

@MainActor
func probe_QuartzCore_CALayer_backing_layer_layoutSublayers_override(_ r: Recorder) {
    let log = Log()
    let view = LoggingView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    view.log = log
    (view.layer as? LoggingLayer)?.log = log
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(view)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    _ = log.take()
    view.setNeedsLayout()
    r.record("marked", log.take())
    CATransaction.flush()
    r.record("flush", log.take())
}
