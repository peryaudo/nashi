// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProvider_init_dataInfo(_ r: Recorder) {
    let _: (UnsafeMutableRawPointer?, UnsafeRawPointer, Int, CGDataProviderReleaseDataCallback) -> CGDataProvider? = { a0, a1, a2, a3 in CGDataProvider(dataInfo: a0, data: a1, size: a2, releaseData: a3) }
    r.record("compiles", true)
}
