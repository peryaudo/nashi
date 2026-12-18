// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_type_CGBitmapInfo(_ r: Recorder) {
    let type: CGBitmapInfo.Type = CGBitmapInfo.self
    _ = type
    r.record("compiles", true)
}
