// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_disabling_custom_view_item(_ r: Recorder) {
    let control = UIControl(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
    let item = UIBarButtonItem(customView: control)
    item.isEnabled = false
    r.record("item", item.isEnabled)
    r.record("controlEnabled", control.isEnabled)
    r.record("interaction", control.isUserInteractionEnabled)
    item.isEnabled = true
    r.record("reenabledItem", item.isEnabled)
    r.record("reenabledControl", control.isEnabled)
}
