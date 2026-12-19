// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class LayoutWatcher: UIScrollView {
    var count = 0
    override func layoutSubviews() {
        super.layoutSubviews()
        count += 1
    }
}

@MainActor
func probe_UIKit_UIScrollView_layout_changes(_ r: Recorder) {
    let v = LayoutWatcher(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.layoutIfNeeded()
    v.count = 0
    v.contentOffset = CGPoint(x: 20, y: 35)
    v.layoutIfNeeded()
    r.record("offset", v.count)
    v.count = 0
    v.contentOffset = CGPoint(x: 20, y: 35)
    v.layoutIfNeeded()
    r.record("same", v.count)
    v.count = 0
    v.bounds.origin = CGPoint(x: 40, y: 50)
    v.layoutIfNeeded()
    r.record("bounds", v.count)
    v.count = 0
    v.contentSize = CGSize(width: 600, height: 600)
    v.layoutIfNeeded()
    r.record("size", v.count)
    v.count = 0
    v.contentInset = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    v.layoutIfNeeded()
    r.record("inset", v.count)
}
