// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class InsetTransitionAlwaysToAutomatic: UIScrollView {
    var log: [[Double]] = []
    override func adjustedContentInsetDidChange() {
        super.adjustedContentInsetDidChange()
        let safe = safeAreaInsets
        let adjusted = adjustedContentInset
        let offset = contentOffset
        log.append([safe.top, safe.left, safe.bottom, safe.right,
                    adjusted.top, adjusted.left, adjusted.bottom, adjusted.right,
                    offset.x, offset.y].map(Double.init))
    }
}

@MainActor
func probe_UIKit_UIScrollView_adjusted_callback_always_to_automatic(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let v = InsetTransitionAlwaysToAutomatic(frame: window.bounds)
    v.contentSize = CGSize(width: 40, height: 50)
    window.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    v.contentInsetAdjustmentBehavior = .always
    window.layoutIfNeeded()
    v.layoutIfNeeded()

    func recordState(_ phase: String) {
        let safe = v.safeAreaInsets
        let adjusted = v.adjustedContentInset
        let offset = v.contentOffset
        r.record(phase + "Safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
        r.record(phase + "Adjusted", [adjusted.top, adjusted.left, adjusted.bottom, adjusted.right].map(Double.init), as: .geometry)
        r.record(phase + "Offset", [offset.x, offset.y].map(Double.init), as: .geometry)
        r.record(phase + "Callbacks", v.log)
    }
    v.log.removeAll()
    recordState("before")
    v.log.removeAll()
    v.contentInsetAdjustmentBehavior = .automatic
    recordState("automatic")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("automaticLayout")
}
