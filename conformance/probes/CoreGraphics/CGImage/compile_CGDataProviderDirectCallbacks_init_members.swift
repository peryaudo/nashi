// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderDirectCallbacks_init_members(_ r: Recorder) {
    let _: (UInt32, CGDataProviderGetBytePointerCallback?, CGDataProviderReleaseBytePointerCallback?, CGDataProviderGetBytesAtPositionCallback?, CGDataProviderReleaseInfoCallback?) -> CGDataProviderDirectCallbacks = { a0, a1, a2, a3, a4 in CGDataProviderDirectCallbacks(version: a0, getBytePointer: a1, releaseBytePointer: a2, getBytesAtPosition: a3, releaseInfo: a4) }
    r.record("compiles", true)
}
