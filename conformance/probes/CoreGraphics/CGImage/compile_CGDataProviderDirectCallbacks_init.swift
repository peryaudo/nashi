// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderDirectCallbacks_init(_ r: Recorder) {
    let _: () -> CGDataProviderDirectCallbacks = { CGDataProviderDirectCallbacks() }
    r.record("compiles", true)
}
