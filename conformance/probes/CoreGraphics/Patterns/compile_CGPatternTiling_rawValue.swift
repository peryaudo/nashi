// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGPatternTiling_rawValue(_ r: Recorder) {
    let _: Int32 = CGPatternTiling.constantSpacing.rawValue
    r.record("compiles", true)
}
