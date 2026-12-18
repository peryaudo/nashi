// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_nettle_shelter(_ r: Recorder) {
    let value: CGRect = CGRect(x: 11.0, y: 8.0, width: -8, height: -6)
    let points = [CGPoint(x: 3.0, y: 2.0), CGPoint(x: 11.0, y: 2.0), CGPoint(x: 3.0, y: 8.0), CGPoint(x: 11.0, y: 8.0), CGPoint(x: 3.0, y: 4.0), CGPoint(x: 11.0, y: 4.0), CGPoint(x: 6.0, y: 2.0), CGPoint(x: 6.0, y: 8.0), CGPoint(x: 6.0, y: 4.0), CGPoint(x: 1.0, y: -1.0), CGPoint(x: CGFloat.nan, y: 4.0)]
    r.record("contained", points.map { value.contains($0) })
}
