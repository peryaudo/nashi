// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_harbor_marble_pendant(_ r: Recorder) {
    let value = CGRect(x: 0.2, y: 0.2, width: -0.7, height: -0.7)
    let result = value.offsetBy(dx: 0.4, dy: 0.4)
    r.record("components", [result.origin.x, result.origin.y, result.size.width, result.size.height].map {
        String(Double($0).bitPattern, radix: 16)
    })
}
