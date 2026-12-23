// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_possibleTitles_readback(_ r: Recorder) {
    let item = UIBarButtonItem(title: "Edit", style: .plain, target: nil, action: nil)
    item.possibleTitles = ["Done", "Finished"]
    r.record("titles", item.possibleTitles.map { $0.sorted() })
    r.record("title", item.title)
    item.possibleTitles = []
    r.record("empty", item.possibleTitles.map { $0.sorted() })
    item.possibleTitles = nil
    r.record("nil", item.possibleTitles.map { $0.sorted() })
}
