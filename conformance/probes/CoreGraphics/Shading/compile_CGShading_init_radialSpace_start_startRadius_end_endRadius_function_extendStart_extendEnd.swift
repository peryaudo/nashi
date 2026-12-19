// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGShading_init_radialSpace_start_startRadius_end_endRadius_function_extendStart_extendEnd(_ r: Recorder) {
    let _: (CGColorSpace, CGPoint, CGFloat, CGPoint, CGFloat, CGFunction, Bool, Bool) -> CGShading? = CGShading.init(radialSpace:start:startRadius:end:endRadius:function:extendStart:extendEnd:)
    r.record("compiles", true)
}
