// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_item_hide_flags(_ r: Recorder) {
    let item = UINavigationItem(title: "Station")
    item.hidesBackButton = true
    r.record("assigned", item.hidesBackButton)
    for animated in [false, true] {
        item.setHidesBackButton(false, animated: animated)
        r.record("show" + String(animated), item.hidesBackButton)
        item.setHidesBackButton(true, animated: animated)
        r.record("hide" + String(animated), item.hidesBackButton)
    }
}
