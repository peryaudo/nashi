// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_CGContext_compile_type_CGFontIndex(_ r: Recorder) {
    let _: CGFontIndex.Type = UInt16.self
    r.record("compiled", true)
}
