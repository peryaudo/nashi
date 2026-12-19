// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_compile_CGBlendMode_destinationOut(_ r: Recorder) {
    let value: CGBlendMode = .destinationOut
    _ = value
    r.record("compiles", true)
}
