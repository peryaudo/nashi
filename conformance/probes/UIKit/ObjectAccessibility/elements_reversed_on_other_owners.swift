// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_elements_reversed_on_other_owners(_ r: Recorder) {
    let items: [NSObject] = [UIView(), UINavigationItem(title: "a"), NSObject(), UIScrollView()]
    let owners: [(String, NSObject)] = [("scroll", UIScrollView()), ("control", UIControl()), ("image", UIImageView())]
    for (key, owner) in owners {
        owner.accessibilityElements = items
        owner.accessibilityElements = Array(items.reversed())
        let list: [Any] = owner.accessibilityElements ?? []
        let positions: [Int] = list.map { element in
            items.firstIndex { $0 === (element as AnyObject) } ?? -1
        }
        r.record(key + ".positions", positions)
    }
}
