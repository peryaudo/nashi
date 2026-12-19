// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_tiling_raw_negative(_ r: Recorder) {
    let value = CGPatternTiling(rawValue: -1)
    r.record("accepted", value != nil)
    r.record("raw", value?.rawValue)
}
