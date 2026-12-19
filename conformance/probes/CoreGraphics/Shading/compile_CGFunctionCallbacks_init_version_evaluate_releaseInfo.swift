// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGFunctionCallbacks_init_version_evaluate_releaseInfo(_ r: Recorder) {
    let _: (UInt32, CGFunctionEvaluateCallback?, CGFunctionReleaseInfoCallback?) -> CGFunctionCallbacks = CGFunctionCallbacks.init(version:evaluate:releaseInfo:)
    r.record("compiles", true)
}
