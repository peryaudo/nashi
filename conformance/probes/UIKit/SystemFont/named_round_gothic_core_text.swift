// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SystemFont_named_round_gothic_core_text(_ r: Recorder) {
    let font = CTFontCreateWithName("HiraMaruProN-W4" as CFString, 100, nil)
    r.record("ascent", Double(CTFontGetAscent(font)), as: .geometry)
    r.record("descent", Double(CTFontGetDescent(font)), as: .geometry)
    r.record("leading", Double(CTFontGetLeading(font)), as: .geometry)
    r.record("capHeight", Double(CTFontGetCapHeight(font)), as: .geometry)
    r.record("xHeight", Double(CTFontGetXHeight(font)), as: .geometry)
    r.record("postScriptName", CTFontCopyPostScriptName(font) as String)
    r.record("familyName", CTFontCopyFamilyName(font) as String)
    r.record("fullName", CTFontCopyFullName(font) as String)
}
