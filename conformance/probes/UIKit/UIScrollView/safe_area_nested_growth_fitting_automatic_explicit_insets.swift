// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class GrowthInsetFittingAutomaticExplicitInsets: UIScrollView {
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
func probe_UIKit_UIScrollView_safe_area_nested_growth_fitting_automatic_explicit_insets(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let outer = UIScrollView(frame: window.bounds)
    outer.contentSize = CGSize(width: window.bounds.width - 40, height: 300)
    outer.contentInsetAdjustmentBehavior = .automatic
    outer.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 20, right: 0)
    let top = UIView(frame: CGRect(x: 0, y: 0, width: window.bounds.width, height: 180))
    let bottom = UIView(frame: CGRect(x: 0, y: window.bounds.height - 180, width: window.bounds.width, height: 180))
    let nearBottom = UIView(frame: CGRect(x: 0, y: window.bounds.height - 210, width: window.bounds.width, height: 180))
    let nested = GrowthInsetFittingAutomaticExplicitInsets(frame: top.frame)
    nested.contentSize = CGSize(width: 600, height: 900)
    outer.addSubview(top)
    outer.addSubview(bottom)
    outer.addSubview(nearBottom)
    outer.addSubview(nested)

    func recordState(_ phase: String) {
        for (key, view) in [("Top", top), ("Bottom", bottom), ("NearBottom", nearBottom), ("Nested", nested as UIView)] {
            let safe = view.safeAreaInsets
            r.record(phase + key + "Safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
        }
        let adjusted = nested.adjustedContentInset
        let offset = nested.contentOffset
        let outerAdjusted = outer.adjustedContentInset
        r.record(phase + "NestedAdjusted", [adjusted.top, adjusted.left, adjusted.bottom, adjusted.right].map(Double.init), as: .geometry)
        r.record(phase + "NestedOffset", [offset.x, offset.y].map(Double.init), as: .geometry)
        r.record(phase + "OuterAdjusted", [outerAdjusted.top, outerAdjusted.left, outerAdjusted.bottom, outerAdjusted.right].map(Double.init), as: .geometry)
        r.record(phase + "OuterOffset", [outer.contentOffset.x, outer.contentOffset.y].map(Double.init), as: .geometry)
        r.record(phase + "Callbacks", nested.log)
    }
    nested.log.removeAll()
    window.addSubview(outer)
    recordState("entry")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    top.layoutIfNeeded()
    bottom.layoutIfNeeded()
    nearBottom.layoutIfNeeded()
    nested.layoutIfNeeded()
    recordState("entryLayout")
    nested.log.removeAll()
    outer.contentSize = CGSize(width: window.bounds.width, height: window.bounds.height + 600)
    recordState("grown")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    top.layoutIfNeeded()
    bottom.layoutIfNeeded()
    nearBottom.layoutIfNeeded()
    nested.layoutIfNeeded()
    recordState("grownLayout")
}
