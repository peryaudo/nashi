// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGPatternCallbacks_version(_ r: Recorder) {
    var value = CGPatternCallbacks()
    value.version = 0
    let _: UInt32 = value.version
    r.record("compiles", true)
}
