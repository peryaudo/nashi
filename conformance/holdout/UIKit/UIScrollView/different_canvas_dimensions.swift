// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_different_canvas_dimensions(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentSize = CGSize(width: 85, height: 123)
    r.record("size", [v.contentSize.width, v.contentSize.height].map(Double.init), as: .geometry)
    r.record("frame", [v.frame.origin.x, v.frame.origin.y, v.frame.size.width, v.frame.size.height].map(Double.init), as: .geometry)
}
