// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProvider_data(_ r: Recorder) {
    let _: (CGDataProvider) -> CFData? = { $0.data }
    r.record("compiles", true)
}
