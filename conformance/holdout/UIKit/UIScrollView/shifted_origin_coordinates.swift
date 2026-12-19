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
    r.record("bounds", v.bounds, as: .geometry)
    r.record("layerBounds", v.layer.bounds, as: .geometry)
    r.record("frame", v.frame, as: .geometry)
    r.record("center", v.center, as: .geometry)
}
