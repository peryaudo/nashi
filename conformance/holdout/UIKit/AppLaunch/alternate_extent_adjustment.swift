// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_alternate_extent_adjustment(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    let controller = UIViewController()
    let window = UIWindow(frame: CGRect(x: 4, y: 6, width: 83, height: 153))
    defer { window.isHidden = true; window.rootViewController = nil }
    r.record("before", rectValues(controller.view.frame), as: .geometry)
    window.rootViewController = controller
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    r.record("shown", rectValues(controller.view.frame), as: .geometry)
    window.frame = CGRect(x: 7, y: 2, width: 123, height: 98)
    window.layoutIfNeeded()
    r.record("resized", rectValues(controller.view.frame), as: .geometry)
}
