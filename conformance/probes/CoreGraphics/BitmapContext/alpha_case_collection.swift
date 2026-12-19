// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_alpha_case_collection(_ r: Recorder) {
    let cases = CGImageAlphaInfo.allCases
    r.record("type", String(reflecting: type(of: cases)))
    r.record("rawValues", cases.map { $0.rawValue })
}
