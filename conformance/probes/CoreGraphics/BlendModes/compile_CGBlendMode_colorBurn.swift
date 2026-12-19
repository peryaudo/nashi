// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_compile_CGBlendMode_colorBurn(_ r: Recorder) {
    let value: CGBlendMode = .colorBurn
    _ = value
    r.record("compiles", true)
}
