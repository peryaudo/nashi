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
func probe_QuartzCore_CATransaction_granite_valley_redraw_order(_ r: Recorder) {
    let log = Log()
    let parent = watchedView(log, "ridge", CGRect(x: 0, y: 0, width: 80, height: 60))
    let child = watchedView(log, "creek", CGRect(x: 5, y: 5, width: 30, height: 30))
    parent.addSubview(child)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 90, height: 90))
    window.addSubview(parent)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    r.record("first", log.take())
    child.setNeedsDisplay()
    parent.setNeedsDisplay()
    child.setNeedsLayout()
    r.record("marked", log.take())
    CATransaction.flush()
    r.record("flush", log.take())
    CATransaction.flush()
    r.record("again", log.take())
}
