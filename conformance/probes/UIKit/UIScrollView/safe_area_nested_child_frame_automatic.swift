// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class NestedFrameInsetAutomatic: UIScrollView {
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
func probe_UIKit_UIScrollView_safe_area_nested_child_frame_automatic(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let outer = UIScrollView(frame: window.bounds)
    outer.contentSize = CGSize(width: window.bounds.width, height: window.bounds.height + 600)
    outer.contentInsetAdjustmentBehavior = .automatic
    let plain = UIView(frame: CGRect(x: 0, y: 0, width: window.bounds.width, height: 180))
    let nested = NestedFrameInsetAutomatic(frame: plain.frame)
    nested.contentSize = CGSize(width: 600, height: 900)
    outer.addSubview(plain)
    outer.addSubview(nested)
    window.addSubview(outer)
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    nested.layoutIfNeeded()

    func recordState(_ phase: String) {
        let plainSafe = plain.safeAreaInsets
        let safe = nested.safeAreaInsets
        let adjusted = nested.adjustedContentInset
        let offset = nested.contentOffset
        r.record(phase + "PlainSafe", [plainSafe.top, plainSafe.left, plainSafe.bottom, plainSafe.right].map(Double.init), as: .geometry)
        r.record(phase + "NestedSafe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
        r.record(phase + "NestedAdjusted", [adjusted.top, adjusted.left, adjusted.bottom, adjusted.right].map(Double.init), as: .geometry)
        r.record(phase + "NestedOffset", [offset.x, offset.y].map(Double.init), as: .geometry)
        r.record(phase + "Callbacks", nested.log)
    }
    nested.log.removeAll()
    recordState("before")
    nested.log.removeAll()
    plain.frame.origin.y = 100
    nested.frame.origin.y = 100
    recordState("inside")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    nested.layoutIfNeeded()
    plain.layoutIfNeeded()
    recordState("insideLayout")
    nested.log.removeAll()
    plain.frame.origin.y = outer.contentSize.height - 180
    nested.frame.origin.y = outer.contentSize.height - 180
    recordState("bottom")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    nested.layoutIfNeeded()
    plain.layoutIfNeeded()
    recordState("bottomLayout")
    nested.log.removeAll()
    plain.frame.origin.y = 0
    nested.frame.origin.y = 0
    recordState("returned")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    nested.layoutIfNeeded()
    plain.layoutIfNeeded()
    recordState("returnedLayout")
}
