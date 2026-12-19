// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProvider_init_sequential(_ r: Recorder) {
    let _: (UnsafeMutableRawPointer?, UnsafePointer<CGDataProviderSequentialCallbacks>) -> CGDataProvider? = { a0, a1 in CGDataProvider(sequentialInfo: a0, callbacks: a1) }
    r.record("compiles", true)
}
