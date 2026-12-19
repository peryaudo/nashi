// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_compile_CGBlendMode_rawValue(_ r: Recorder) {
    let value: (CGBlendMode) -> Int32 = { mode in mode.rawValue }
    _ = value
    r.record("compiles", true)
}
