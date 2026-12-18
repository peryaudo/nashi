// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGMutablePath_init(_ r: Recorder) {
    let call: () -> CGMutablePath = { CGMutablePath() }
    _ = call
    r.record("compiles", true)
}
