// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Row: NSObject {
    @objc dynamic var score: Int

    init(score: Int) {
        self.score = score
    }
}

func probe_Foundation_NSSortDescriptor_sort_key_path_exposed(_ r: Recorder) {
    let descriptor = NSSortDescriptor(keyPath: \Row.score, ascending: true)
    let values = NSArray(array: [Row(score: 4), Row(score: 1)])
    r.record("order", values.sortedArray(using: [descriptor]).map { ($0 as! Row).score })
}
