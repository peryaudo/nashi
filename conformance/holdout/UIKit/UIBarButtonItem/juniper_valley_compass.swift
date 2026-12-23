// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_juniper_valley_compass(_ r: Recorder) {
    let kinds: [(String, UIBarButtonItem.SystemItem)] = [("trash", .trash), ("cancel", .cancel), ("close", .close), ("search", .search), ("fixed", .fixedSpace)]
    for (name, kind) in kinds.reversed() {
        let item = UIBarButtonItem(barButtonSystemItem: kind, target: nil, action: nil)
        r.record(name, [item.title != nil, item.image != nil, item.isEnabled, item.target != nil, item.action != nil])
        r.record(name + ".style", item.style.rawValue)
        r.record(name + ".width", item.width)
        r.record(name + ".number", kind.rawValue)
        r.record(name + ".roundTrip", UIBarButtonItem.SystemItem(rawValue: kind.rawValue) == kind)
    }
}
