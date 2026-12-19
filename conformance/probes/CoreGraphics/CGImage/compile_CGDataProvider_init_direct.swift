// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProvider_init_direct(_ r: Recorder) {
    let _: (UnsafeMutableRawPointer?, off_t, UnsafePointer<CGDataProviderDirectCallbacks>) -> CGDataProvider? = { a0, a1, a2 in CGDataProvider(directInfo: a0, size: a1, callbacks: a2) }
    r.record("compiles", true)
}
