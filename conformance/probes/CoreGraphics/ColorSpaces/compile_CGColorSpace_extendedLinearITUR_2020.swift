// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_extendedLinearITUR_2020(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.extendedLinearITUR_2020 }
    r.record("compiled", true)
}
