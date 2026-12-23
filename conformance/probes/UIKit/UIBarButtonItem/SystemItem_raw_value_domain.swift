// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private let systemItems: [(String, UIBarButtonItem.SystemItem)] = [
    ("done", .done), ("cancel", .cancel), ("edit", .edit), ("save", .save), ("add", .add), ("flexibleSpace", .flexibleSpace),
    ("fixedSpace", .fixedSpace), ("compose", .compose), ("reply", .reply), ("action", .action), ("organize", .organize),
    ("bookmarks", .bookmarks), ("search", .search), ("refresh", .refresh), ("stop", .stop), ("camera", .camera), ("trash", .trash),
    ("play", .play), ("pause", .pause), ("rewind", .rewind), ("fastForward", .fastForward), ("undo", .undo), ("redo", .redo),
    ("pageCurl", .pageCurl), ("close", .close), ("writingTools", .writingTools),
]

@MainActor
func probe_UIKit_UIBarButtonItem_SystemItem_raw_value_domain(_ r: Recorder) {
    for raw in -8...64 {
        let kind = UIBarButtonItem.SystemItem(rawValue: raw)
        r.record("raw_\(raw)", kind.flatMap { value in systemItems.first { $0.1 == value }?.0 ?? "other" })
    }
    r.record("minimum", UIBarButtonItem.SystemItem(rawValue: .min) != nil)
    r.record("maximum", UIBarButtonItem.SystemItem(rawValue: .max) != nil)
}
