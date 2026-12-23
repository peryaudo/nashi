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
func probe_QuartzCore_CALayer_same_value_change_before_commit(_ r: Recorder) {
    let log = Log()
    let view = watchedView(log, "view", CGRect(x: 0, y: 0, width: 40, height: 40))
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(view)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    _ = log.take()
    view.layer.borderWidth = view.layer.borderWidth
    CATransaction.begin()
    view.setNeedsLayout()
    CATransaction.commit()
    r.record("commit", log.take())
    CATransaction.flush()
    r.record("flush", log.take())
}
