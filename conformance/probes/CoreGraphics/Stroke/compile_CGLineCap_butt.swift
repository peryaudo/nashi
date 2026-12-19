// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGLineCap_butt(_ r: Recorder) {
    let value: CGLineCap = .butt
    _ = value
    r.record("compiles", true)
}
