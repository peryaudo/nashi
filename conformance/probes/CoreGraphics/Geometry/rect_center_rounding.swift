// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_center_rounding(_ r: Recorder) {
    let value = CGRect(x: 0.1, y: 0.2, width: 0.4, height: 0.5)
    r.record("midpointBits", [value.midX, value.midY].map {
        String(Double($0).bitPattern, radix: 16)
    })
}
