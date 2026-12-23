// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_compile_attribute_names(_ r: Recorder) {
    let _: CFString = kCTKernAttributeName
    let _: CFString = kCTLigatureAttributeName
    let _: CFString = kCTTrackingAttributeName
    let _: CFString = kCTBaselineOffsetAttributeName
    let _: CFString = kCTSuperscriptAttributeName
    let _: CFString = kCTStrokeColorAttributeName
    let _: CFString = kCTStrokeWidthAttributeName
    let _: CFString = kCTUnderlineStyleAttributeName
    let _: CFString = kCTUnderlineColorAttributeName
    r.record("compiled", true)
}
