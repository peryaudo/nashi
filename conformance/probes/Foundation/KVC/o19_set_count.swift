// SPDX-License-Identifier: Apache-2.0
// O19: @count on an NSSet.
import Foundation
import ProbeKit

private final class Item: NSObject {
    @objc var n: NSNumber?
    @objc var name: String?
    init(_ n: Int?, _ name: String? = nil) {
        self.n = n.map { NSNumber(value: $0) }
        self.name = name
    }
}

func probe_Foundation_KVC_o19_set_count(_ r: Recorder) {
    let s = NSSet(array: [Item(1), Item(2), Item(3)])
    r.record("count", s.value(forKeyPath: "@count") as? Int)
}
