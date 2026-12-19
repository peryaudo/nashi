// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_type_CGPatternReleaseInfoCallback(_ r: Recorder) {
    let _: CGPatternReleaseInfoCallback = { (_: UnsafeMutableRawPointer?) in }
    r.record("compiles", true)
}
