// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_fractional_negative_extent(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentSize = CGSize(width: -12.2, height: 2.0 / 7.0)
    r.record("bits", [v.contentSize.width, v.contentSize.height].map { String(Double($0).bitPattern) })
    r.record("frame", [v.frame.origin.x, v.frame.origin.y, v.frame.size.width, v.frame.size.height].map(Double.init), as: .geometry)
}
