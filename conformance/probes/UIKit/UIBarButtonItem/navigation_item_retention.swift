// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_navigation_item_retention(_ r: Recorder) {
    let nav = UINavigationItem(title: "N")
    weak var watched: UIBarButtonItem?
    autoreleasepool {
        let item = UIBarButtonItem()
        watched = item
        nav.rightBarButtonItem = item
    }
    r.record("held", watched != nil)
    autoreleasepool { nav.rightBarButtonItems = nil }
    r.record("released", watched == nil)
}
