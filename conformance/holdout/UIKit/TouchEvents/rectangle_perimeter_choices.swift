// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_rectangle_perimeter_choices(_ r: Recorder) {
    let v = UIView(frame: .zero)
    v.bounds = CGRect(x: 12, y: 14, width: 22, height: 32)
    let points: [CGPoint] = [CGPoint(x: 12, y: 14), CGPoint(x: 34, y: 14), CGPoint(x: 12, y: 46), CGPoint(x: 33, y: 45), CGPoint(x: 11, y: 14)]
    r.record("inside", points.map { point in v.point(inside: point, with: nil) })
}
