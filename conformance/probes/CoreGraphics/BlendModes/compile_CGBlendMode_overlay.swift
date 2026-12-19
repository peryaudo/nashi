// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_compile_CGBlendMode_overlay(_ r: Recorder) {
    let value: CGBlendMode = .overlay
    _ = value
    r.record("compiles", true)
}
