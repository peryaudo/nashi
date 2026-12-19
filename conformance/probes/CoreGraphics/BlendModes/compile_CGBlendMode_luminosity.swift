// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_compile_CGBlendMode_luminosity(_ r: Recorder) {
    let value: CGBlendMode = .luminosity
    _ = value
    r.record("compiles", true)
}
