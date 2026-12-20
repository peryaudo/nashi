// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_item_mode_roundtrip(_ r: Recorder) {
    let item = UINavigationItem(title: "Station")
    for mode in [UINavigationItem.LargeTitleDisplayMode.automatic, .always, .never, .inline] {
        item.largeTitleDisplayMode = mode
        r.record("large" + String(mode.rawValue), item.largeTitleDisplayMode.rawValue)
    }
    for mode in [UINavigationItem.BackButtonDisplayMode.default, .generic, .minimal] {
        item.backButtonDisplayMode = mode
        r.record("back" + String(mode.rawValue), item.backButtonDisplayMode.rawValue)
    }
}
