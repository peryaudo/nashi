// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGShading_init_radialHeadroom_space_start_startRadius_end_endRadius_function_extendStart_extendEnd(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let _: (Float, CGColorSpace, CGPoint, CGFloat, CGPoint, CGFloat, CGFunction, Bool, Bool) -> CGShading? = CGShading.init(radialHeadroom:space:start:startRadius:end:endRadius:function:extendStart:extendEnd:)
    }
    r.record("compiles", true)
}
