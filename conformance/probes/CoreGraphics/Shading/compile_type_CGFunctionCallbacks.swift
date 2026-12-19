// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_type_CGFunctionCallbacks(_ r: Recorder) {
    let _: CGFunctionCallbacks.Type = CGFunctionCallbacks.self
    r.record("compiles", true)
}
