// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderSequentialCallbacks_init_members(_ r: Recorder) {
    let _: (UInt32, CGDataProviderGetBytesCallback?, CGDataProviderSkipForwardCallback?, CGDataProviderRewindCallback?, CGDataProviderReleaseInfoCallback?) -> CGDataProviderSequentialCallbacks = { a0, a1, a2, a3, a4 in CGDataProviderSequentialCallbacks(version: a0, getBytes: a1, skipForward: a2, rewind: a3, releaseInfo: a4) }
    r.record("compiles", true)
}
