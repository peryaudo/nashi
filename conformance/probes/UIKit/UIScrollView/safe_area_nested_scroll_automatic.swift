// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class NestedSafeAreaAutomatic: UIScrollView {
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
func probe_UIKit_UIScrollView_safe_area_nested_scroll_automatic(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let outer = UIScrollView(frame: window.bounds)
    outer.contentSize = CGSize(width: window.bounds.width, height: window.bounds.height + 600)
    outer.contentInsetAdjustmentBehavior = .automatic
    let v = NestedSafeAreaAutomatic(frame: CGRect(x: 0, y: 0, width: window.bounds.width, height: 180))
    v.contentSize = CGSize(width: 600, height: 900)
    outer.addSubview(v)

    func recordState(_ phase: String) {
        let safe = v.safeAreaInsets
        r.record(phase + "Safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
        let adjusted = v.adjustedContentInset
        let offset = v.contentOffset
        r.record(phase + "Adjusted", [adjusted.top, adjusted.left, adjusted.bottom, adjusted.right].map(Double.init), as: .geometry)
        r.record(phase + "Offset", [offset.x, offset.y].map(Double.init), as: .geometry)
        r.record(phase + "Callbacks", v.log)
        r.record(phase + "OuterOffset", [outer.contentOffset.x, outer.contentOffset.y].map(Double.init), as: .geometry)
    }
    v.log.removeAll()
    window.addSubview(outer)
    recordState("entry")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("entryLayout")
    v.log.removeAll()
    outer.contentOffset = .zero
    recordState("zero")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("zeroLayout")
    v.log.removeAll()
    outer.contentOffset = CGPoint(x: 0, y: 100)
    recordState("further")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("furtherLayout")
    v.log.removeAll()
    let end = outer.contentSize.height - outer.bounds.height + outer.adjustedContentInset.bottom
    outer.contentOffset = CGPoint(x: 0, y: end)
    recordState("end")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("endLayout")
}
