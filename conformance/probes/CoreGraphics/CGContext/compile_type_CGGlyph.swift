// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_CGContext_compile_type_CGGlyph(_ r: Recorder) {
    let _: CGGlyph.Type = CGFontIndex.self
    r.record("compiled", true)
}
