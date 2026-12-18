// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_prairie_foxglove_parasol(_ r: Recorder) {
    let value = CGRect(x: -3, y: 4, width: CGFloat.nan, height: 10)
    let points: [CGPoint] = [
        CGPoint(x: 0, y: 8),
        CGPoint(x: -3, y: 8),
        CGPoint(x: -4, y: 8),
        CGPoint(x: 100000, y: 8),
        CGPoint(x: 0, y: 3),
        CGPoint(x: 0, y: 14),
    ]
    r.record("contained", points.map { value.contains($0) })
}
