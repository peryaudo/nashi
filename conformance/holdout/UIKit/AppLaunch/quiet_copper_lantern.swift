// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_quiet_copper_lantern(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 7, y: 19, width: 201, height: 133))
    let controller = UIViewController()
    defer { window.isHidden = true; window.rootViewController = nil }
    let content = UIView(frame: CGRect(x: 11, y: 3, width: 67, height: 29))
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
