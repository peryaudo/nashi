// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpaceUsesITUR_2100TF(_ r: Recorder) {
    let _: (CGColorSpace) -> Bool = CGColorSpaceUsesITUR_2100TF
    r.record("compiled", true)
}
