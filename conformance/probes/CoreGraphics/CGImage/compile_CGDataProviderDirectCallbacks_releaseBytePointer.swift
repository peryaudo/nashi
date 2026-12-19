// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderDirectCallbacks_releaseBytePointer(_ r: Recorder) {
    let _: (CGDataProviderDirectCallbacks) -> CGDataProviderReleaseBytePointerCallback? = { $0.releaseBytePointer }
    r.record("compiles", true)
}
