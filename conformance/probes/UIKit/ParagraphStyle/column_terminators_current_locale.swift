// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_column_terminators_current_locale(_ r: Recorder) {
    let characters: [(String, Unicode.Scalar)] = [
        ("period", "."), ("comma", ","), ("arabicDecimal", "\u{066B}"),
        ("tab", "\t"), ("newline", "\n"), ("digit", "1")
    ]
    func members(_ key: String, _ set: CharacterSet) {
        for (name, scalar) in characters {
            r.record(key + "." + name, set.contains(scalar))
        }
    }
    members("nil", NSTextTab.columnTerminators(for: nil))
}
