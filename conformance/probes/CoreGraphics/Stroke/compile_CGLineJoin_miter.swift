// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGLineJoin_miter(_ r: Recorder) {
    let value: CGLineJoin = .miter
    _ = value
    r.record("compiles", true)
}
