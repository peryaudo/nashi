// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CGDataProviderDirectCallbacks(_ r: Recorder) {
    let _: CGDataProviderDirectCallbacks.Type = CGDataProviderDirectCallbacks.self
    r.record("compiles", true)
}
