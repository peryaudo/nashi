// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_tab_options_round_trip(_ r: Recorder) {
    let t = NSTextTab(textAlignment: .natural, location: 100,
                      options: [.columnTerminators: CharacterSet(charactersIn: ",;"),
                                NSTextTab.OptionKey(rawValue: "custom"): "kept"])
    r.record("keys", t.options.keys.map { $0.rawValue }.sorted())
    r.record("alignment", t.alignment.rawValue)
    let set = t.options[.columnTerminators] as? CharacterSet
    r.record("hasSet", set != nil)
    r.record("comma", set?.contains(","))
    r.record("semicolon", set?.contains(";"))
    r.record("period", set?.contains("."))
    r.record("custom", t.options[NSTextTab.OptionKey(rawValue: "custom")] as? String)
}
