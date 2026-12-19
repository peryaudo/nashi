// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGPatternTiling_constantSpacing(_ r: Recorder) {
    let _: CGPatternTiling = .constantSpacing
    r.record("compiles", true)
}
