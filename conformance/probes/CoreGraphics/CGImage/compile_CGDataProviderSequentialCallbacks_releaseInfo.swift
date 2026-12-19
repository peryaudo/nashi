// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderSequentialCallbacks_releaseInfo(_ r: Recorder) {
    let _: (CGDataProviderSequentialCallbacks) -> CGDataProviderReleaseInfoCallback? = { $0.releaseInfo }
    r.record("compiles", true)
}
