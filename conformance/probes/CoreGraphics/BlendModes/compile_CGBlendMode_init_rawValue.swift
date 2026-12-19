// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_compile_CGBlendMode_init_rawValue(_ r: Recorder) {
    let value: (Int32) -> CGBlendMode? = CGBlendMode.init(rawValue:)
    _ = value
    r.record("compiles", true)
}
