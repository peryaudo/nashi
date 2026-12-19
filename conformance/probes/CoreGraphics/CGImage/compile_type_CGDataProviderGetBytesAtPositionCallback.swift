// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CGDataProviderGetBytesAtPositionCallback(_ r: Recorder) {
    let _: CGDataProviderGetBytesAtPositionCallback.Type = CGDataProviderGetBytesAtPositionCallback.self
    r.record("compiles", true)
}
