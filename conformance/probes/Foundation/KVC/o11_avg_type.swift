// SPDX-License-Identifier: Apache-2.0
// O11: the class and encoding of the @avg.n answer, with a fractional and a whole result.
import Foundation
import ProbeKit

private final class Item: NSObject {
    @objc var n: NSNumber?
    init(_ n: Int) { self.n = NSNumber(value: n) }
}

func probe_Foundation_KVC_o11_avg_type(_ r: Recorder) {
    let frac = NSArray(array: [Item(1), Item(2), Item(4)]).value(forKeyPath: "@avg.n") as? NSNumber
    r.record("frac_type", frac.map { String(cString: $0.objCType) })
    r.record("frac_value", frac?.doubleValue)
    let whole = NSArray(array: [Item(2), Item(4)]).value(forKeyPath: "@avg.n") as? NSNumber
    r.record("whole_type", whole.map { String(cString: $0.objCType) })
    r.record("whole_value", whole?.doubleValue)
}
