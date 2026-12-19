// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CGDataProviderReleaseBytePointerCallback(_ r: Recorder) {
    let _: CGDataProviderReleaseBytePointerCallback.Type = CGDataProviderReleaseBytePointerCallback.self
    r.record("compiles", true)
}
