// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGPatternCallbacks_init_version_drawPattern_releaseInfo(_ r: Recorder) {
    let _: (UInt32, CGPatternDrawPatternCallback?, CGPatternReleaseInfoCallback?) -> CGPatternCallbacks = CGPatternCallbacks.init(version:drawPattern:releaseInfo:)
    r.record("compiles", true)
}
