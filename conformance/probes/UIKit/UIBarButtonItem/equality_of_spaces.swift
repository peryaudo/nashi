// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_equality_of_spaces(_ r: Recorder) {
    r.record("flexible", UIBarButtonItem.flexibleSpace() == UIBarButtonItem.flexibleSpace())
    r.record("fixed", UIBarButtonItem.fixedSpace(5) == UIBarButtonItem.fixedSpace(5))
    let set: Set<UIBarButtonItem> = [UIBarButtonItem(), UIBarButtonItem(), UIBarButtonItem.flexibleSpace()]
    r.record("setCount", set.count)
    r.record("fixedWidths", UIBarButtonItem.fixedSpace(5).isEqual(UIBarButtonItem.fixedSpace(10)))
    r.record("flexibleAndFixed", UIBarButtonItem.flexibleSpace().isEqual(UIBarButtonItem.fixedSpace(0)))
    for kind in ["fixed", "flexible"] {
        func make() -> UIBarButtonItem {
            kind == "fixed" ? UIBarButtonItem.fixedSpace(5) : UIBarButtonItem.flexibleSpace()
        }
        let tagged = make(), tinted = make(), disabled = make()
        tagged.tag = 3
        tinted.tintColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
        disabled.isEnabled = false
        r.record(kind + ".tag", make().isEqual(tagged))
        r.record(kind + ".tintColor", make().isEqual(tinted))
        r.record(kind + ".enabled", make().isEqual(disabled))
    }
}
