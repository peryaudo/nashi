// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderDirectCallbacks_getBytePointer(_ r: Recorder) {
    let _: (CGDataProviderDirectCallbacks) -> CGDataProviderGetBytePointerCallback? = { $0.getBytePointer }
    r.record("compiles", true)
}
