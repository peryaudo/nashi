// SPDX-License-Identifier: Apache-2.0
// O11: @sum.n with a nil element.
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

func probe_Foundation_KVC_o11_sum_nil(_ r: Recorder) {
    let a = NSArray(array: [Item(1), Item(nil), Item(4)])
    r.record("as_double", a.value(forKeyPath: "@sum.n") as? Double)
}
