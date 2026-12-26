// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_elements_holding_values_and_lists(_ r: Recorder) {
    let owners: [(String, NSObject)] = [("controller", UIViewController()), ("item", UINavigationItem(title: "Tools"))]
    let inner: [Any] = ["x", "y", "z"]
    for (key, owner) in owners {
        owner.accessibilityElements = ["first", 7, inner]
        let list = owner.accessibilityElements ?? []
        r.record(key + ".count", list.count)
        r.record(key + ".string", list.count > 0 ? list[0] as? String : nil)
        r.record(key + ".number", list.count > 1 ? list[1] as? Int : nil)
        r.record(key + ".nestedCount", list.count > 2 ? (list[2] as? [Any])?.count ?? -1 : -1)
    }
}
