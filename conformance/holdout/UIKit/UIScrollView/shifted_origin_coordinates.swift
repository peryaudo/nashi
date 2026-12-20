// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_shifted_origin_coordinates(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentOffset = CGPoint(x: 42, y: 17)
    r.record("bounds", [v.bounds.origin.x, v.bounds.origin.y, v.bounds.size.width, v.bounds.size.height].map(Double.init), as: .geometry)
    r.record("layerBounds", [v.layer.bounds.origin.x, v.layer.bounds.origin.y, v.layer.bounds.size.width, v.layer.bounds.size.height].map(Double.init), as: .geometry)
    r.record("frame", [v.frame.origin.x, v.frame.origin.y, v.frame.size.width, v.frame.size.height].map(Double.init), as: .geometry)
    r.record("center", [v.center.x, v.center.y].map(Double.init), as: .geometry)
}
