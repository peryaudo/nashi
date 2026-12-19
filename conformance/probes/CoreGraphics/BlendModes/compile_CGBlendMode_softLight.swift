// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_compile_CGBlendMode_softLight(_ r: Recorder) {
    let value: CGBlendMode = .softLight
    _ = value
    r.record("compiles", true)
}
