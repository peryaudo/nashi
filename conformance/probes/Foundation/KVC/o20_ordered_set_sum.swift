// SPDX-License-Identifier: Apache-2.0
// O20: @count and @sum.n on an NSOrderedSet.
import Foundation
import ProbeKit

private final class Item: NSObject {
    @objc var n: NSNumber?
    @objc var name: String?
    @objc var tags: NSArray = []
    init(_ n: Int?, _ name: String? = nil, tags: [String] = []) {
        self.n = n.map { NSNumber(value: $0) }
        self.name = name
        self.tags = tags as NSArray
    }
}

func probe_Foundation_KVC_o20_ordered_set_sum(_ r: Recorder) {
    let s = NSOrderedSet(array: [Item(1), Item(2), Item(4)])
    r.record("count", (s.value(forKeyPath: "@count") as? NSNumber)?.intValue)
    r.record("sum", (s.value(forKeyPath: "@sum.n") as? NSNumber)?.doubleValue)
    r.record("max", (s.value(forKeyPath: "@max.n") as? NSNumber)?.intValue)
}
