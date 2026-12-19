// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderSequentialCallbacks_init(_ r: Recorder) {
    let _: () -> CGDataProviderSequentialCallbacks = { CGDataProviderSequentialCallbacks() }
    r.record("compiles", true)
}
