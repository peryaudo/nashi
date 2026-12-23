// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_custom_view_assigned_to_titled_item(_ r: Recorder) {
    let view = UIView()
    let item = UIBarButtonItem(title: "Kept", style: .prominent, target: nil, action: nil)
    item.customView = view
    r.record("sameView", item.customView === view)
    r.record("title", item.title)
    r.record("style", item.style.rawValue)
    item.customView = nil
    r.record("cleared", item.customView == nil)
    r.record("titleAfter", item.title)
}
