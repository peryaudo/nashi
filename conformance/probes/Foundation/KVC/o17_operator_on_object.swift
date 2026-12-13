// SPDX-License-Identifier: Apache-2.0
// O17: @count sent to a plain object; the call is last and may end the process.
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

func probe_Foundation_KVC_o17_operator_on_object(_ r: Recorder) {
    let o = Owner()
    r.record("before", o.items.count)
    r.record("result_is_nil", o.value(forKeyPath: "@count") == nil)
}
