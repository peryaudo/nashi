// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_saffron_bluff_cradle(_ r: Recorder) {
    weak var firstWatched: UIView?
    weak var secondWatched: UIView?
    var item: UIBarButtonItem?
    autoreleasepool {
        let first = UIView()
        firstWatched = first
        item = UIBarButtonItem(customView: first)
    }
    autoreleasepool {
        let second = UIView()
        secondWatched = second
        item?.customView = second
    }
    r.record("earlierGone", firstWatched == nil)
    r.record("laterKept", secondWatched != nil)
    autoreleasepool { item = nil }
    r.record("laterGone", secondWatched == nil)
}
