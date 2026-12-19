// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProvider_init_data(_ r: Recorder) {
    let _: (CFData) -> CGDataProvider? = { a0 in CGDataProvider(data: a0) }
    r.record("compiles", true)
}
