// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CGDataProviderSequentialCallbacks(_ r: Recorder) {
    let _: CGDataProviderSequentialCallbacks.Type = CGDataProviderSequentialCallbacks.self
    r.record("compiles", true)
}
