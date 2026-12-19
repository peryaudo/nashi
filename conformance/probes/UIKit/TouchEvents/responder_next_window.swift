// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_responder_next_window(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let controller = UIViewController()
    let child = UIView()
    controller.view.addSubview(child)
    window.rootViewController = controller
    window.isHidden = false
    defer { window.isHidden = true }
    var cursor: UIResponder? = child
    var chain: [String] = []
    for _ in 0..<16 {
        guard let current = cursor else { break }
        if current === child { chain.append("child") }
        else if current === controller.view { chain.append("root") }
        else if current === controller { chain.append("controller") }
        else if current === window { chain.append("window") }
        else if current === UIApplication.shared { chain.append("application") }
        else { chain.append("other") }
        cursor = current.next
    }
    r.record("chain", chain)
    r.record("terminated", cursor == nil)
}
