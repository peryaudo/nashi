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
    var label = ""
    override func layoutSubviews() {
        super.layoutSubviews()
        log?.entries.append("layoutSubviews " + label)
    }
}

@MainActor
private func watchedView(_ log: Log, _ label: String, _ frame: CGRect) -> WatchedView {
    let view = WatchedView(frame: frame)
    view.log = log
    view.label = label
    return view
}

@MainActor
func probe_QuartzCore_CATransaction_layout_shown_sibling_order(_ r: Recorder) {
    let log = Log()
    let first = watchedView(log, "first", CGRect(x: 0, y: 0, width: 40, height: 40))
    let second = watchedView(log, "second", CGRect(x: 50, y: 0, width: 40, height: 40))
    let firstChild = watchedView(log, "firstChild", CGRect(x: 0, y: 0, width: 10, height: 10))
    let secondChild = watchedView(log, "secondChild", CGRect(x: 0, y: 0, width: 10, height: 10))
    first.addSubview(firstChild)
    second.addSubview(secondChild)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(first)
    window.addSubview(second)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    _ = log.take()
    secondChild.setNeedsLayout()
    first.setNeedsLayout()
    firstChild.setNeedsLayout()
    second.setNeedsLayout()
    CATransaction.flush()
    r.record("flush", log.take())
}
