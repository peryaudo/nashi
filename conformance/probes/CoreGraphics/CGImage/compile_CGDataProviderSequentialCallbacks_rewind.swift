// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderSequentialCallbacks_rewind(_ r: Recorder) {
    let _: (CGDataProviderSequentialCallbacks) -> CGDataProviderRewindCallback? = { $0.rewind }
    r.record("compiles", true)
}
