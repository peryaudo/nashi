// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGFunctionCallbacks_init(_ r: Recorder) {
    let _: () -> CGFunctionCallbacks = CGFunctionCallbacks.init
    r.record("compiles", true)
}
