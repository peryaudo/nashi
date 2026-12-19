// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_blend_raw_type(_ r: Recorder) {
    r.record("type", String(reflecting: CGBlendMode.RawValue.self))
}
