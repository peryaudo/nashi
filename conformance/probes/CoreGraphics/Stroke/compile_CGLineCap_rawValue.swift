// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGLineCap_rawValue(_ r: Recorder) {
    let read: (CGLineCap) -> Int32 = { $0.rawValue }
    _ = read
    r.record("compiles", true)
}
