// SPDX-License-Identifier: Apache-2.0
// O12: @max.n of 3, nil, 1, 2.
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

func probe_Foundation_KVC_o12_max(_ r: Recorder) {
    let a = NSArray(array: [Item(3), Item(nil), Item(1), Item(2)])
    r.record("max", a.value(forKeyPath: "@max.n") as? Int)
}
