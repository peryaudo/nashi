// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CFData_equal(_ r: Recorder) {
    let _: (CFData, CFData) -> Bool = { $0 == $1 }
    r.record("compiles", true)
}
