// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_utType(_ r: Recorder) {
    let _: (CGImage) -> CFString? = { $0.utType }
    r.record("compiles", true)
}
