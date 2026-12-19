// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderDirectCallbacks_version(_ r: Recorder) {
    let _: (CGDataProviderDirectCallbacks) -> UInt32 = { $0.version }
    r.record("compiles", true)
}
