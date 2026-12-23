// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_group_release_and_item_retention(_ r: Recorder) {
    let item = UIBarButtonItem()
    weak var watched: UIBarButtonItemGroup?
    autoreleasepool {
        let group = item.creatingFixedGroup()
        watched = group
    }
    r.record("groupReleased", watched == nil)
    r.record("itemGroupNil", item.buttonGroup == nil)

    weak var held: UIBarButtonItem?
    var keeper: UIBarButtonItemGroup?
    autoreleasepool {
        let other = UIBarButtonItem()
        held = other
        keeper = other.creatingFixedGroup()
    }
    r.record("groupHoldsItem", held != nil)
    withExtendedLifetime(keeper) {}
}
