// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_grove_holly_thimble(_ r: Recorder) {
    let value = CGRect(x: -5, y: -7, width: 3, height: 9)
    let result = value.insetBy(dx: -CGFloat.infinity, dy: 2)
    let components = [result.origin.x, result.origin.y, result.size.width, result.size.height]
    r.record("result", components.map { String(Double($0).bitPattern, radix: 16) })
}
