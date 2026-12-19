// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CGDataProviderRewindCallback(_ r: Recorder) {
    let _: CGDataProviderRewindCallback.Type = CGDataProviderRewindCallback.self
    r.record("compiles", true)
}
