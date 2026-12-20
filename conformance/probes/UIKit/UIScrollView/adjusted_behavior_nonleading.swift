// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_adjusted_behavior_nonleading(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    let v = UIScrollView(frame: window.bounds)
    v.contentSize = CGSize(width: 600, height: 900)
    window.isHidden = false
    defer { window.isHidden = true }
    window.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    v.contentOffset = CGPoint(x: 20, y: 35)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    
    func recordState(_ phase: String) {
        let safe = v.safeAreaInsets
        let adjusted = v.adjustedContentInset
        let offset = v.contentOffset
        r.record(phase + "Safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
        r.record(phase + "Adjusted", [adjusted.top, adjusted.left, adjusted.bottom, adjusted.right].map(Double.init), as: .geometry)
        r.record(phase + "Offset", [offset.x, offset.y].map(Double.init), as: .geometry)
    }
    recordState("before")
    v.contentInsetAdjustmentBehavior = .never
    recordState("never")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("neverLayout")
    v.contentInsetAdjustmentBehavior = .automatic
    recordState("automatic")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("automaticLayout")
}
