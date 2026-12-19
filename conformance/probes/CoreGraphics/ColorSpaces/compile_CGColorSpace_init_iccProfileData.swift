// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_init_iccProfileData(_ r: Recorder) {
    let _: (CFData) -> CGColorSpace? = CGColorSpace.init(iccProfileData:)
    r.record("compiled", true)
}
