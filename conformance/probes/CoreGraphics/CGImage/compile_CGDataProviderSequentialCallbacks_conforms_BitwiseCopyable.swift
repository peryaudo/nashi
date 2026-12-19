// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderSequentialCallbacks_conforms_BitwiseCopyable(_ r: Recorder) {
    func need<T: BitwiseCopyable>(_: T.Type) {}
    need(CGDataProviderSequentialCallbacks.self)
    r.record("compiles", true)
}
