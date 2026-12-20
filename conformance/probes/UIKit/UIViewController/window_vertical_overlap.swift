// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_window_vertical_overlap(_ r: Recorder) {
    func edges(_ view: UIView) -> [Double] {
        let i = view.safeAreaInsets
        return [Double(i.top), Double(i.left), Double(i.bottom), Double(i.right)]
    }

    let controller = UIViewController()
    let window = UIWindow(frame: CGRect(x: 40, y: 0, width: 300, height: 600))
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    let origins: [CGFloat] = [0, 20, 62, 100, 140, 260, 274]
    var roots: [[Double]] = []
    var windows: [[Double]] = []
    for y in origins {
        window.frame = CGRect(x: 40, y: y, width: 300, height: 600)
        ProbeRunLoop.run(for: 0.03)
        roots.append(edges(controller.view))
        windows.append(edges(window))
    }
    r.record("originRoot", roots)
    r.record("originWindow", windows)

    roots.removeAll()
    windows.removeAll()
    let heights: [CGFloat] = [200, 400, 600, 740, 760, 774, 790]
    for height in heights {
        window.frame = CGRect(x: 40, y: 100, width: 300, height: height)
        ProbeRunLoop.run(for: 0.03)
        roots.append(edges(controller.view))
        windows.append(edges(window))
    }
    r.record("heightRoot", roots)
    r.record("heightWindow", windows)
}
