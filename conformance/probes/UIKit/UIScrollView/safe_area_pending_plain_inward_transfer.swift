// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_safe_area_pending_plain_inward_transfer(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let parent = UIView(frame: CGRect(x: 0, y: 100, width: window.bounds.width, height: 360))
    window.addSubview(parent)
    let v = UIView(frame: CGRect(x: 0, y: 0, width: window.bounds.width, height: 180))
    parent.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    let destinationWindow = UIWindow(frame: UIScreen.main.bounds)
    destinationWindow.isHidden = false
    defer { destinationWindow.isHidden = true }
    let destination = UIView(frame: CGRect(x: 0, y: 100, width: destinationWindow.bounds.width, height: 360))
    destinationWindow.addSubview(destination)
    destinationWindow.layoutIfNeeded()

    func recordState(_ phase: String) {
        let safe = v.safeAreaInsets
        r.record(phase + "Safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
    }
    recordState("before")
    parent.frame.origin.y = 0
    recordState("moved")
    destination.addSubview(v)
    recordState("transferred")
    window.layoutIfNeeded()
    destinationWindow.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("afterLayout")
}
