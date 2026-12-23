// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_mossy_anchor_matching_posts(_ r: Recorder) {
    func tab(_ text: String) -> NSTextTab {
        NSTextTab(textAlignment: .center, location: 64, options: [.columnTerminators: CharacterSet(charactersIn: text)])
    }
    r.record("sameSet", tab("ab") == tab("ba"))
    r.record("sameSetHash", tab("ab").hash == tab("ba").hash)
    r.record("differentSet", tab("ab") == tab("abc"))
    let read = tab("#").options[.columnTerminators] as? CharacterSet
    r.record("member", read?.contains("#"))
    r.record("outsider", read?.contains("."))
}
