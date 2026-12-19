// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_point_edges(_ r: Recorder) {
    let v = UIView(frame: .zero)
    v.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    let points: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 100, y: 0), CGPoint(x: 0, y: 100), CGPoint(x: 100, y: 100), CGPoint(x: 99.999, y: 99.999), CGPoint(x: -0.001, y: 0)]
    r.record("inside", points.map { point in v.point(inside: point, with: nil) })
}
