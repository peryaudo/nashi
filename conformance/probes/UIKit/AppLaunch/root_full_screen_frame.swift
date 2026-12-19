// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_root_full_screen_frame(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    let window = UIWindow(frame: UIScreen.main.bounds)
    let controller = UIViewController()
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    ProbeRunLoop.turn(2)
    r.record("windowBounds", rectValues(window.bounds), as: .geometry)
    r.record("rootFrame", rectValues(controller.view.frame), as: .geometry)
    r.record("attachment", controller.view.window === window)
}
