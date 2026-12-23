// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_tab_equality(_ r: Recorder) {
    func tab(_ alignment: NSTextAlignment, _ location: CGFloat, _ terminators: String?) -> NSTextTab {
        var options: [NSTextTab.OptionKey: Any] = [:]
        if let terminators {
            options[.columnTerminators] = CharacterSet(charactersIn: terminators)
        }
        return NSTextTab(textAlignment: alignment, location: location, options: options)
    }
    func compare(_ key: String, _ a: NSTextTab, _ b: NSTextTab) {
        r.record(key + ".isEqual", a.isEqual(b))
        r.record(key + ".operator", a == b)
        r.record(key + ".hashEqual", a.hash == b.hash)
    }
    compare("same", tab(.left, 10, nil), tab(.left, 10, nil))
    compare("alignment", tab(.left, 10, nil), tab(.right, 10, nil))
    compare("location", tab(.left, 10, nil), tab(.left, 11, nil))
    compare("optionPresence", tab(.left, 10, nil), tab(.left, 10, "."))
    compare("optionValue", tab(.left, 10, ","), tab(.left, 10, "."))
    compare("optionSame", tab(.left, 10, "."), tab(.left, 10, "."))
    func keyed(_ key: String) -> NSTextTab {
        NSTextTab(textAlignment: .left, location: 10, options: [NSTextTab.OptionKey(rawValue: key): "value"])
    }
    compare("otherKeySameCount", keyed("first"), keyed("second"))
    r.record("againstNil", tab(.left, 10, nil).isEqual(nil))
    r.record("againstString", tab(.left, 10, nil).isEqual("tab"))
}
