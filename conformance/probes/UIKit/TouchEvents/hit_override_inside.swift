// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

private final class TouchExtendedView: UIView {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool { true }
}

@MainActor
func probe_UIKit_TouchEvents_hit_override_inside(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let child = TouchExtendedView(frame: CGRect(x: 20, y: 20, width: 20, height: 20))
    root.addSubview(child)
    r.record("outsideChild", root.hitTest(CGPoint(x: 90, y: 90), with: nil) === child)
}
