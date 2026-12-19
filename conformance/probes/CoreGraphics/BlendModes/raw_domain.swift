// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_raw_domain(_ r: Recorder) {
    r.record("results", (Int32(0)...Int32(27)).map { input in CGBlendMode(rawValue: input).map { mode in String(mode.rawValue) } ?? "nil" })
}
