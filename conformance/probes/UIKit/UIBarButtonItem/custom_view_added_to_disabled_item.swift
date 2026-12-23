// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_custom_view_added_to_disabled_item(_ r: Recorder) {
    let control = UIControl(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
    let item = UIBarButtonItem()
    item.isEnabled = false
    item.customView = control
    r.record("item", item.isEnabled)
    r.record("controlEnabled", control.isEnabled)
    r.record("interaction", control.isUserInteractionEnabled)
}
