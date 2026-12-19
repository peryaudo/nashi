// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

private final class TouchRedirectingView: UIView {
    var destination: UIView?
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { destination }
}

@MainActor
func probe_UIKit_TouchEvents_hit_override_redirect(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let child = TouchRedirectingView(frame: root.bounds)
    let elsewhere = UIView()
    child.destination = elsewhere
    root.addSubview(child)
    r.record("redirected", root.hitTest(CGPoint(x: 20, y: 20), with: nil) === elsewhere)
}
