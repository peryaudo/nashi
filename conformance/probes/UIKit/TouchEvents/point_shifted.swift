// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_point_shifted(_ r: Recorder) {
    let v = UIView(frame: .zero)
    v.bounds = CGRect(x: 10, y: 20, width: 100, height: 100)
    let points: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 20), CGPoint(x: 110, y: 20), CGPoint(x: 10, y: 120), CGPoint(x: 109, y: 119)]
    r.record("inside", points.map { point in v.point(inside: point, with: nil) })
}
