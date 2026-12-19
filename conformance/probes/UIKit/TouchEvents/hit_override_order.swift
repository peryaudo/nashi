// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

private final class TouchTracingView: UIView {
    var label = ""
    var note: ((String) -> Void)?
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        note?(label + ":hit:" + String(Double(point.x)) + "," + String(Double(point.y)))
        return super.hitTest(point, with: event)
    }
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        note?(label + ":inside:" + String(Double(point.x)) + "," + String(Double(point.y)))
        return super.point(inside: point, with: event)
    }
}

@MainActor
func probe_UIKit_TouchEvents_hit_override_order(_ r: Recorder) {
    var log: [String] = []
    let root = TouchTracingView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    root.label = "root"
    root.note = { entry in log.append(entry) }
    for index in 0..<3 {
        let sibling = TouchTracingView(frame: CGRect(x: 10 * index, y: 0, width: 60, height: 60))
        sibling.label = "sibling" + String(index)
        sibling.note = root.note
        root.addSubview(sibling)
        let child = TouchTracingView(frame: CGRect(x: 5, y: 5, width: 20, height: 20))
        child.label = "child" + String(index)
        child.note = root.note
        sibling.addSubview(child)
        if index == 2 { sibling.isHidden = true }
    }
    _ = root.hitTest(CGPoint(x: 20, y: 15), with: nil)
    r.record("log", log)
}
