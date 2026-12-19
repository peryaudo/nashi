// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGLineCap_square(_ r: Recorder) {
    let value: CGLineCap = .square
    _ = value
    r.record("compiles", true)
}
