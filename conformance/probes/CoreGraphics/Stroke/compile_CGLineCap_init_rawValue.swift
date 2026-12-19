// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGLineCap_init_rawValue(_ r: Recorder) {
    let call: (Int32) -> CGLineCap? = { CGLineCap(rawValue: $0) }
    _ = call
    r.record("compiles", true)
}
