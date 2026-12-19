// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGLineCap_round(_ r: Recorder) {
    let value: CGLineCap = .round
    _ = value
    r.record("compiles", true)
}
