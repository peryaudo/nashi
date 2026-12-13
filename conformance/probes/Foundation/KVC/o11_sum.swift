// SPDX-License-Identifier: Apache-2.0
// O11: @sum.n of 1, 2, 4.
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

func probe_Foundation_KVC_o11_sum(_ r: Recorder) {
    let v = NSArray(array: [Item(1), Item(2), Item(4)]).value(forKeyPath: "@sum.n")
    r.record("is_nil", v == nil)
    r.record("as_double", v as? Double)
    r.record("is_decimal", v is NSDecimalNumber)
}
