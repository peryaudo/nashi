// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_tiny_fractional_coordinates(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentOffset = CGPoint(x: 12.3, y: 2.0 / 7.0)
    r.record("bits", [v.contentOffset.x, v.contentOffset.y].map { String(Double($0).bitPattern) })
}
