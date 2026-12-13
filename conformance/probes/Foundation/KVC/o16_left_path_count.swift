// SPDX-License-Identifier: Apache-2.0
// O16: items.@count.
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
private final class Owner: NSObject {
    @objc var items: NSArray = NSArray(array: [Item(1), Item(2), Item(4)])
}

func probe_Foundation_KVC_o16_left_path_count(_ r: Recorder) {
    r.record("count", Owner().value(forKeyPath: "items.@count") as? Int)
}
