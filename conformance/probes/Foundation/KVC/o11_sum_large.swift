// SPDX-License-Identifier: Apache-2.0
// O11: the sum of 2^53 and 1.
import Foundation
import ProbeKit

private final class Item: NSObject {
    @objc var n: NSNumber?
    init(_ n: NSNumber) { self.n = n }
}

func probe_Foundation_KVC_o11_sum_large(_ r: Recorder) {
    let big = NSNumber(value: Int64(9007199254740992))
    let v = NSArray(array: [Item(big), Item(NSNumber(value: 1))]).value(forKeyPath: "@sum.n") as? NSNumber
    r.record("decimal", v.map { "\($0.decimalValue)" })
    r.record("description", v?.description)
    r.record("double_minus_2^53", v.map { $0.doubleValue - 9007199254740992.0 })
}
