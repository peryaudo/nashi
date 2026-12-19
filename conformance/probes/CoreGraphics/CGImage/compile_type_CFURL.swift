// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CFURL(_ r: Recorder) {
    let _: CFURL.Type = CFURL.self
    r.record("compiles", true)
}
