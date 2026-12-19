// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CGDataProviderGetBytesCallback(_ r: Recorder) {
    let _: CGDataProviderGetBytesCallback.Type = CGDataProviderGetBytesCallback.self
    r.record("compiles", true)
}
