// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CGDataProviderGetBytePointerCallback(_ r: Recorder) {
    let _: CGDataProviderGetBytePointerCallback.Type = CGDataProviderGetBytePointerCallback.self
    r.record("compiles", true)
}
