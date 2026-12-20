// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_nested_indicator_automatic_end(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let outer = UIScrollView(frame: window.bounds)
    outer.contentSize = CGSize(width: window.bounds.width, height: window.bounds.height + 600)
    outer.contentInsetAdjustmentBehavior = .automatic
    let nested = UIScrollView(frame: CGRect(x: 0, y: outer.contentSize.height - 180, width: window.bounds.width, height: 180))
    nested.contentSize = CGSize(width: 600, height: 900)
    outer.addSubview(nested)
    window.addSubview(outer)
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    nested.layoutIfNeeded()
    outer.contentOffset = CGPoint(x: 0, y: outer.contentSize.height - outer.bounds.height + outer.adjustedContentInset.bottom)
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    nested.layoutIfNeeded()
    nested.contentOffset = CGPoint(x: 20, y: 35)
    r.snapshot("structure", outer, size: outer.bounds.size)
    let safe = nested.safeAreaInsets
    let adjusted = nested.adjustedContentInset
    r.record("nestedSafe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
    r.record("nestedAdjusted", [adjusted.top, adjusted.left, adjusted.bottom, adjusted.right].map(Double.init), as: .geometry)
    r.record("outerOffset", [outer.contentOffset.x, outer.contentOffset.y].map(Double.init), as: .geometry)
}
