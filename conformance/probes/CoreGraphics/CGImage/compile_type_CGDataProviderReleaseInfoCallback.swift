// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CGDataProviderReleaseInfoCallback(_ r: Recorder) {
    let _: CGDataProviderReleaseInfoCallback.Type = CGDataProviderReleaseInfoCallback.self
    r.record("compiles", true)
}
