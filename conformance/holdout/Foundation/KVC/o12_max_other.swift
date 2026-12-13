// SPDX-License-Identifier: Apache-2.0
// O12: @max.n and @min.n of negative numbers.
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

func probe_Foundation_KVC_o12_max_other(_ r: Recorder) {
    let a = NSArray(array: [Item(-5), Item(-2), Item(-9)])
    r.record("max", a.value(forKeyPath: "@max.n") as? Int)
    r.record("min", a.value(forKeyPath: "@min.n") as? Int)
}
