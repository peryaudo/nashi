// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class FrameRootCustomFrame: UIViewController {
    override func loadView() { view = UIView(frame: CGRect(x: 9, y: 13, width: 37, height: 49)) }
}

@MainActor
func probe_UIKit_AppLaunch_root_custom_frame(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    let controller = FrameRootCustomFrame()
    let window = UIWindow(frame: CGRect(x: 8, y: 16, width: 150, height: 230))
    defer { window.isHidden = true; window.rootViewController = nil }
    r.record("before", rectValues(controller.view.frame), as: .geometry)
    window.rootViewController = controller
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    r.record("shown", rectValues(controller.view.frame), as: .geometry)
    window.frame = CGRect(x: 10, y: 20, width: 180, height: 120)
    window.layoutIfNeeded()
    r.record("resized", rectValues(controller.view.frame), as: .geometry)
}
