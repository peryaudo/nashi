// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_linen_marsh_trellis(_ r: Recorder) {
    let control = UIControl(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
    control.isEnabled = false
    let item = UIBarButtonItem(customView: control)
    r.record("itemBefore", item.isEnabled)
    item.isEnabled = false
    item.isEnabled = true
    r.record("control", [control.isEnabled, control.isUserInteractionEnabled])
    item.title = "Lid"
    item.isSelected = true
    r.record("readback", [item.isSelected, item.customView === control])
    r.record("title", item.title)
}
