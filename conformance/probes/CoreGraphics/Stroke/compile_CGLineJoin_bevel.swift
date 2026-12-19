// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGLineJoin_bevel(_ r: Recorder) {
    let value: CGLineJoin = .bevel
    _ = value
    r.record("compiles", true)
}
