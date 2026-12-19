// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_decimal_balance_at_dusk(_ r: Recorder) {
    let value = CGRect(x: 0.6, y: 0.7, width: 0.1, height: 0.4)
    r.record("midpointBits", [value.midX, value.midY].map {
        String(Double($0).bitPattern, radix: 16)
    })
}
