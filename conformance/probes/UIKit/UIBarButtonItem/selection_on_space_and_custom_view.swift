// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_selection_on_space_and_custom_view(_ r: Recorder) {
    let space = UIBarButtonItem.fixedSpace(4)
    let custom = UIBarButtonItem(customView: UIView())
    for (name, item) in [("space", space), ("custom", custom)] {
        item.isSelected = true
        item.isHidden = true
        r.record(name, [item.isSelected, item.isHidden, item.isEnabled, item.changesSelectionAsPrimaryAction])
    }
}
