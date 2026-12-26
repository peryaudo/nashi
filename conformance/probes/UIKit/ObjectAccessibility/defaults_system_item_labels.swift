// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private let systemItems: [(String, UIBarButtonItem.SystemItem)] = [
    ("done", .done), ("cancel", .cancel), ("edit", .edit), ("save", .save), ("add", .add), ("flexibleSpace", .flexibleSpace),
    ("fixedSpace", .fixedSpace), ("compose", .compose), ("reply", .reply), ("action", .action), ("organize", .organize),
    ("bookmarks", .bookmarks), ("search", .search), ("refresh", .refresh), ("stop", .stop), ("camera", .camera), ("trash", .trash),
    ("play", .play), ("pause", .pause), ("rewind", .rewind), ("fastForward", .fastForward), ("undo", .undo), ("redo", .redo),
    ("pageCurl", .pageCurl), ("close", .close), ("writingTools", .writingTools),
]

@MainActor
func probe_UIKit_ObjectAccessibility_defaults_system_item_labels(_ r: Recorder) {
    let label = UILabel()
    label.text = "x"
    r.record("labelElement", label.isAccessibilityElement)
    for (name, kind) in systemItems {
        let item = UIBarButtonItem(barButtonSystemItem: kind, target: nil, action: nil)
        r.record(name + ".element", item.isAccessibilityElement)
        r.record(name + ".label", item.accessibilityLabel)
        r.record(name + ".value", item.accessibilityValue)
        r.record(name + ".traits", item.accessibilityTraits.rawValue)
    }
}
