// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_indicator_window_entry(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let v = UIScrollView(frame: window.bounds)
    v.contentSize = CGSize(width: 600, height: 900)
    window.addSubview(v)
    r.snapshot("structure", v, size: v.bounds.size)
}
