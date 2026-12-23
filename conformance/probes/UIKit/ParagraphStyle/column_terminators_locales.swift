// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_column_terminators_locales(_ r: Recorder) {
    let characters: [(String, Unicode.Scalar)] = [
        ("period", "."), ("comma", ","), ("arabicDecimal", "\u{066B}"),
        ("tab", "\t"), ("newline", "\n"), ("digit", "1")
    ]
    func members(_ key: String, _ set: CharacterSet) {
        for (name, scalar) in characters {
            r.record(key + "." + name, set.contains(scalar))
        }
    }
    for identifier in ["en_US", "de_DE", "fr_FR", "ar_SA", "de_CH", "en_DE", "es_MX"] {
        members(identifier, NSTextTab.columnTerminators(for: Locale(identifier: identifier)))
    }
}
