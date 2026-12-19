// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_type_CGLineCap(_ r: Recorder) {
    let type: CGLineCap.Type = CGLineCap.self
    _ = type
    r.record("compiles", true)
}
