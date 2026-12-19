// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGFunctionCallbacks_evaluate(_ r: Recorder) {
    let _: WritableKeyPath<CGFunctionCallbacks, CGFunctionEvaluateCallback?> = \CGFunctionCallbacks.evaluate
    r.record("compiles", true)
}
