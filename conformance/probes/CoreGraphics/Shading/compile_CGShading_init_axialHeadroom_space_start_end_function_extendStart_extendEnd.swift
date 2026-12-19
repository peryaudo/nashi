// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGShading_init_axialHeadroom_space_start_end_function_extendStart_extendEnd(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let _: (Float, CGColorSpace, CGPoint, CGPoint, CGFunction, Bool, Bool) -> CGShading? = CGShading.init(axialHeadroom:space:start:end:function:extendStart:extendEnd:)
    }
    r.record("compiles", true)
}
