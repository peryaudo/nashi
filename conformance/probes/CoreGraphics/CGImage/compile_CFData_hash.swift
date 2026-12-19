// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CFData_hash(_ r: Recorder) {
    let _: (CFData, inout Hasher) -> Void = { $0.hash(into: &$1) }
    r.record("compiles", true)
}
