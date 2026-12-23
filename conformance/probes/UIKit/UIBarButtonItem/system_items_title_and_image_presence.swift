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
func probe_UIKit_UIBarButtonItem_system_items_title_and_image_presence(_ r: Recorder) {
    for (name, kind) in systemItems {
        let item = UIBarButtonItem(barButtonSystemItem: kind, target: nil, action: nil)
        r.record(name, [item.title != nil, item.image != nil, item.landscapeImagePhone != nil])
    }
}
