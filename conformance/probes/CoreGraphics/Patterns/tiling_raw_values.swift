// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_tiling_raw_values(_ r: Recorder) {
    let modes: [CGPatternTiling] = [.noDistortion, .constantSpacingMinimalDistortion, .constantSpacing]
    r.record("raw", modes.map { $0.rawValue })
    r.record("roundTrip", modes.map { CGPatternTiling(rawValue: $0.rawValue) == $0 })
}
