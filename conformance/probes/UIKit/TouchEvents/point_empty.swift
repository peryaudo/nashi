// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_point_empty(_ r: Recorder) {
    let v = UIView(frame: .zero)
    v.bounds = CGRect(x: 0, y: 0, width: 0, height: 100)
    let points: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 50), CGPoint(x: 1, y: 50)]
    r.record("inside", points.map { point in v.point(inside: point, with: nil) })
}
