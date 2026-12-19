// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_nested(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.addSubview(UIView(frame: CGRect(x: 10, y: 15, width: 20, height: 25)))
    v.addSubview(UIView(frame: CGRect(x: 80, y: 120, width: 30, height: 40)))
    let nested = UIScrollView(frame: CGRect(x: 20, y: 30, width: 40, height: 35))
    nested.contentSize = CGSize(width: 120, height: 140)
    nested.contentOffset = CGPoint(x: 10, y: 15)
    v.addSubview(nested)
    v.contentOffset = CGPoint(x: 20, y: 35)
    r.snapshot("structure", v, size: v.bounds.size)
}
