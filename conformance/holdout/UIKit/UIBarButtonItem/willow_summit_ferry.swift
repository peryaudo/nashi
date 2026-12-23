// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_willow_summit_ferry(_ r: Recorder) {
    let fresh = UIBarButtonItem()
    let base = UIBarItem()
    for name in ["tag", "setEnabled:", "title", "setLandscapeImagePhone:"] {
        r.record("base." + name, base.responds(to: NSSelectorFromString(name)))
    }
    for (name, item) in [("fresh", fresh as UIBarItem)] {
        r.record(name + ".words", item.title)
        r.record(name + ".pictures", [item.image != nil, item.landscapeImagePhone != nil, item.largeContentSizeImage != nil])
        r.record(name + ".flags", item.isEnabled)
        r.record(name + ".number", item.tag)
    }
    fresh.isHidden = true
    fresh.sharesBackground = false
    fresh.hidesSharedBackground = true
    r.record("toggled", [fresh.isHidden, fresh.sharesBackground, fresh.hidesSharedBackground, fresh.isSelected, fresh.changesSelectionAsPrimaryAction])
}
