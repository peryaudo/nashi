// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Entry: NSObject {
    @objc dynamic var value: Double

    init(_ value: Double) {
        self.value = value
    }
}

func probe_Foundation_SortDescriptor_object_double_infinity(_ r: Recorder) {
    let comparator = SortDescriptor(\Entry.value)
    let pairs: [(Double, Double)] = [(-.infinity, 1), (.infinity, 1), (-.infinity, .infinity), (.infinity, .infinity)]
    r.record("results", pairs.map { comparator.compare(Entry($0.0), Entry($0.1)).rawValue })
}
