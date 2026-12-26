// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_hint_defaults_detached_views(_ r: Recorder) {
    let views: [(String, UIView)] = [("view", UIView()), ("label", UILabel()), ("button", UIButton(type: .system)), ("toggle", UISwitch())]
    for (key, view) in views {
        r.record(key + ".hint", view.accessibilityHint)
        r.record(key + ".elementsIsNil", view.accessibilityElements == nil)
        r.record(key + ".elementsCount", view.accessibilityElements?.count ?? -1)
    }
}
