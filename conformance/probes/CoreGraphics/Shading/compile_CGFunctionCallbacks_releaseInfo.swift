// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGFunctionCallbacks_releaseInfo(_ r: Recorder) {
    let _: WritableKeyPath<CGFunctionCallbacks, CGFunctionReleaseInfoCallback?> = \CGFunctionCallbacks.releaseInfo
    r.record("compiles", true)
}
