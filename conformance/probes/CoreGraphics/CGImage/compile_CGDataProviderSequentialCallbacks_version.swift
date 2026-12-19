// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderSequentialCallbacks_version(_ r: Recorder) {
    let _: (CGDataProviderSequentialCallbacks) -> UInt32 = { $0.version }
    r.record("compiles", true)
}
