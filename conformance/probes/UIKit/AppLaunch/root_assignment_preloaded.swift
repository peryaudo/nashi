// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_root_assignment_preloaded(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 12, y: 20, width: 145, height: 215))
    let controller = UIViewController()
    defer { window.isHidden = true; window.rootViewController = nil }
    let content = UIView(frame: CGRect(x: 4, y: 8, width: 38, height: 52))
    controller.view = content
    window.rootViewController = controller
    r.record("loaded", controller.isViewLoaded)
    r.record("sameView", controller.viewIfLoaded === content)
    r.record("attached", content.window === window)
    r.record("parented", content.superview != nil)
    r.record("subviewCount", window.subviews.count)
    let frame = content.frame
    r.record("frame", [Double(frame.origin.x), Double(frame.origin.y), Double(frame.width), Double(frame.height)], as: .geometry)
}
