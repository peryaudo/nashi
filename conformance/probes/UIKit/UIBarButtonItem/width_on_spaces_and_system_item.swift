// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_width_on_spaces_and_system_item(_ r: Recorder) {
    let flexible = UIBarButtonItem.flexibleSpace()
    let system = UIBarButtonItem(barButtonSystemItem: .add, target: nil, action: nil)
    let spaced = UIBarButtonItem(barButtonSystemItem: .fixedSpace, target: nil, action: nil)
    for (name, item) in [("flexible", flexible), ("system", system), ("fixed", spaced)] {
        item.width = 25
        r.record(name, item.width)
    }
    for (name, kind) in [("done", UIBarButtonItem.SystemItem.done), ("save", .save), ("close", .close)] {
        let item = UIBarButtonItem(barButtonSystemItem: kind, target: nil, action: nil)
        item.width = 25
        r.record(name, item.width)
    }
}
