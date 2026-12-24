// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SystemFont_named_font_name_lookup(_ r: Recorder) {
    let names = ["Hiragino Maru Gothic ProN", "Hiragino Maru Gothic ProN W4", "hiramarupron-w4",
                 "NashiNoSuchFont-W4"]
    for name in names {
        r.record(name, UIFont(name: name, size: 17)?.fontName ?? "nil")
    }
    let unknown = CTFontCreateWithName("NashiNoSuchFont-W4" as CFString, 17, nil)
    r.record("coreTextUnknown", CTFontCopyPostScriptName(unknown) as String)
}
