// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func observe(_ r: Recorder, _ key: String, _ v: UIScrollView) {
    let marks = v.subviews.map { $0.frame }.filter { abs($0.width - 3) < 0.5 && $0.height >= 3 }
    let frames = marks.map { [Double($0.minX), Double($0.minY), Double($0.width), Double($0.height)] }
    r.record(key + "Indicator", frames, as: frames.isEmpty ? .value : .geometry)
    let b = v.bounds
    let i = v.contentInset
    let a = v.adjustedContentInset
    let s = v.safeAreaInsets
    r.record(key + "Bounds", [b.minX, b.minY, b.width, b.height].map(Double.init), as: .geometry)
    r.record(key + "ContentSize", [v.contentSize.width, v.contentSize.height].map(Double.init), as: .geometry)
    r.record(key + "Inset", [i.top, i.left, i.bottom, i.right].map(Double.init), as: .geometry)
    r.record(key + "Adjusted", [a.top, a.left, a.bottom, a.right].map(Double.init), as: .geometry)
    r.record(key + "SafeArea", [s.top, s.left, s.bottom, s.right].map(Double.init), as: .geometry)
}

// Moves the offset by one point and back, so that a view that has not scrolled gets its indicators.
@MainActor
private func nudge(_ v: UIScrollView) {
    let rest = v.contentOffset
    v.setContentOffset(CGPoint(x: rest.x, y: rest.y + 1), animated: false)
    v.layoutIfNeeded()
    v.setContentOffset(rest, animated: false)
    v.layoutIfNeeded()
}

@MainActor
func probe_UIKit_UIScrollView_indicator_rest_window(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let cases: [(String, CGFloat, UIEdgeInsets)] = [
        ("empty", 0, .zero),
        ("short", 100, .zero),
        ("middle", 400, .zero),
        ("tall", 700, .zero),
        ("inset", 200, UIEdgeInsets(top: 100, left: 0, bottom: 300, right: 0)),
    ]
    for (key, height, inset) in cases {
        let v = UIScrollView(frame: window.bounds)
        v.contentInsetAdjustmentBehavior = .always
        window.addSubview(v)
        v.contentSize = CGSize(width: window.bounds.width, height: height)
        v.contentInset = inset
        window.layoutIfNeeded()
        v.layoutIfNeeded()
        observe(r, key + "Untouched", v)
        nudge(v)
        observe(r, key + "Nudged", v)
        v.removeFromSuperview()
    }
}
