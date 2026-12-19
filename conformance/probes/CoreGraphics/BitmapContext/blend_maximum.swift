// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_blend_maximum(_ r: Recorder) {
    let maximum = CGBlendMode.RawValue.max
    let mode = CGBlendMode(rawValue: maximum)
    r.record("input", String(maximum))
    r.record("initialized", mode != nil)
    r.record("rawValue", mode.map { String($0.rawValue) })
}
