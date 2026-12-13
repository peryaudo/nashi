// SPDX-License-Identifier: Apache-2.0
// O12: @max.name and @min.name on strings.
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

func probe_Foundation_KVC_o12_max_string(_ r: Recorder) {
    let a = NSArray(array: [Item(1, "pear"), Item(2, "apple"), Item(3, "zebra")])
    r.record("max", a.value(forKeyPath: "@max.name") as? String)
    r.record("min", a.value(forKeyPath: "@min.name") as? String)
}
