// SPDX-License-Identifier: Apache-2.0
// O16: items.@max.n.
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
    @objc var items: NSArray = NSArray(array: [Item(3), Item(9), Item(5)])
}

func probe_Foundation_KVC_o16_left_path_max(_ r: Recorder) {
    r.record("max", Owner().value(forKeyPath: "items.@max.n") as? Int)
}
