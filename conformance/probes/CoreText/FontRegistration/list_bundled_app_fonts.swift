// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_list_bundled_app_fonts(_ r: Recorder) {
    func postScriptNames() -> [String] {
        ((CTFontManagerCopyAvailablePostScriptNames() as NSArray) as? [String]) ?? []
    }
    func familyNames() -> [String] {
        ((CTFontManagerCopyAvailableFontFamilyNames() as NSArray) as? [String]) ?? []
    }
    func occurrences(_ list: [String], _ name: String) -> Int {
        list.filter { $0 == name }.count
    }
    let ps = postScriptNames()
    let families = familyNames()
    r.record("regular", occurrences(ps, "BIZUDGothic-Regular"))
    r.record("bold", occurrences(ps, "BIZUDGothic-Bold"))
    r.record("family", occurrences(families, "BIZ UDGothic"))
}
