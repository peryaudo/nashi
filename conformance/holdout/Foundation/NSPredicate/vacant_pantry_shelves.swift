// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_vacant_pantry_shelves(_ r: Recorder) {
    let predicate = NSPredicate(format: "shelf == nil")
    let objects: [Any?] = [["aisle": 2], ["shelf": NSNull(), "aisle": 3], ["shelf": "top"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
