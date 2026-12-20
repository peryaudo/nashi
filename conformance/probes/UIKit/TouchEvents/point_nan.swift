// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_point_nan(_ r: Recorder) {
    let v = UIView(frame: .zero)
    v.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    let points: [CGPoint] = [CGPoint(x: CGFloat.nan, y: 10), CGPoint(x: 10, y: CGFloat.nan)]
    r.record("inside", points.map { point in v.point(inside: point, with: nil) })
}
