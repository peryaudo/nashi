// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_museum_display_cases(_ r: Recorder) {
    let predicate = NSPredicate(format: "ANY cases.tag == 7")
    let objects: [Any?] = [["cases": [["tag": 4], ["tag": 7]]], ["cases": [["tag": 6]]], ["cases": [[String: Int]]()]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
