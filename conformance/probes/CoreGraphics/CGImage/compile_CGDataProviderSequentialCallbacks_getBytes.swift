// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderSequentialCallbacks_getBytes(_ r: Recorder) {
    let _: (CGDataProviderSequentialCallbacks) -> CGDataProviderGetBytesCallback? = { $0.getBytes }
    r.record("compiles", true)
}
