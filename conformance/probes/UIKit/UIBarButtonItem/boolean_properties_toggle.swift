// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_boolean_properties_toggle(_ r: Recorder) {
    let item = UIBarButtonItem(title: "B", style: .plain, target: nil, action: nil)
    for value in [true, false] {
        item.isSelected = value
        item.isHidden = value
        item.changesSelectionAsPrimaryAction = value
        item.hidesSharedBackground = value
        item.sharesBackground = value
        item.isSymbolAnimationEnabled = value
        r.record("set_\(value)", [item.isSelected, item.isHidden, item.changesSelectionAsPrimaryAction,
                                  item.hidesSharedBackground, item.sharesBackground, item.isSymbolAnimationEnabled])
    }
}
