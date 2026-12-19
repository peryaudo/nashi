// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGPatternCallbacks_releaseInfo(_ r: Recorder) {
    var value = CGPatternCallbacks()
    value.releaseInfo = { _ in }
    let _: CGPatternReleaseInfoCallback? = value.releaseInfo
    r.record("compiles", true)
}
