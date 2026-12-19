// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGShading_init_axialSpace_start_end_function_extendStart_extendEnd(_ r: Recorder) {
    let _: (CGColorSpace, CGPoint, CGPoint, CGFunction, Bool, Bool) -> CGShading? = CGShading.init(axialSpace:start:end:function:extendStart:extendEnd:)
    r.record("compiles", true)
}
