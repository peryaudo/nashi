// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_custom_view_retention(_ r: Recorder) {
    weak var watched: UIView?
    var item: UIBarButtonItem?
    autoreleasepool {
        let view = UIView()
        watched = view
        item = UIBarButtonItem(customView: view)
    }
    r.record("heldByItem", watched != nil)
    autoreleasepool { item?.customView = nil }
    r.record("releasedAfterClearing", watched == nil)
    r.record("hasView", item?.customView != nil)
}
