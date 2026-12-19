// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGFunctionCallbacks_version(_ r: Recorder) {
    let _: WritableKeyPath<CGFunctionCallbacks, UInt32> = \CGFunctionCallbacks.version
    r.record("compiles", true)
}
