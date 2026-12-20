// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_safe_area_nested_explicit_insets(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let outer = UIScrollView(frame: window.bounds)
    outer.contentSize = CGSize(width: window.bounds.width, height: 1474)
    outer.contentInsetAdjustmentBehavior = .never
    let v = UIScrollView(frame: CGRect(x: 0, y: 0, width: window.bounds.width, height: 180))
    v.contentSize = CGSize(width: 600, height: 900)
    outer.addSubview(v)
    window.addSubview(outer)
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()

    func recordState(_ phase: String) {
        let safe = v.safeAreaInsets
        let adjusted = v.adjustedContentInset
        let outerAdjusted = outer.adjustedContentInset
        r.record(phase + "Safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
        r.record(phase + "Adjusted", [adjusted.top, adjusted.left, adjusted.bottom, adjusted.right].map(Double.init), as: .geometry)
        r.record(phase + "OuterAdjusted", [outerAdjusted.top, outerAdjusted.left, outerAdjusted.bottom, outerAdjusted.right].map(Double.init), as: .geometry)
    }
    recordState("before")
    outer.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 20, right: 0)
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("never")
    outer.contentInsetAdjustmentBehavior = .automatic
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("automatic")
}
