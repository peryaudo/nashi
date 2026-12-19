// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_init_iccData(_ r: Recorder) {
    let _: (CFTypeRef) -> CGColorSpace? = CGColorSpace.init(iccData:)
    r.record("compiled", true)
}
