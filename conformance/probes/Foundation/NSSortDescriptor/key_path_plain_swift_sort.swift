// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct Row { let score: Int }

func probe_Foundation_NSSortDescriptor_key_path_plain_swift_sort(_ r: Recorder) {
    let descriptor = NSSortDescriptor(keyPath: \Row.score, ascending: true)
    let values = NSArray(array: [Row(score: 4), Row(score: 1)])
    let ordered = values.sortedArray(using: [descriptor])
    r.record("order", ordered.compactMap { ($0 as? Row)?.score })
}
