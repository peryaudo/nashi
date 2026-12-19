// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_raw_invalid(_ r: Recorder) {
    let inputs: [Int32] = [-1, 28, 1000]
    r.record("results", inputs.map { input in CGBlendMode(rawValue: input).map { mode in String(mode.rawValue) } ?? "nil" })
}
