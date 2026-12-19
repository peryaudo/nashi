// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderDirectCallbacks_getBytesAtPosition(_ r: Recorder) {
    let _: (CGDataProviderDirectCallbacks) -> CGDataProviderGetBytesAtPositionCallback? = { $0.getBytesAtPosition }
    r.record("compiles", true)
}
