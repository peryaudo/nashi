// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGFunction_init_info_domainDimension_domain_rangeDimension_range_callbacks(_ r: Recorder) {
    let _: (UnsafeMutableRawPointer?, Int, UnsafePointer<CGFloat>?, Int, UnsafePointer<CGFloat>?, UnsafePointer<CGFunctionCallbacks>) -> CGFunction? = CGFunction.init(info:domainDimension:domain:rangeDimension:range:callbacks:)
    r.record("compiles", true)
}
