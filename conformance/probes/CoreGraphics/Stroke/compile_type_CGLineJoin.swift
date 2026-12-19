// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_type_CGLineJoin(_ r: Recorder) {
    let type: CGLineJoin.Type = CGLineJoin.self
    _ = type
    r.record("compiles", true)
}
