// SPDX-License-Identifier: Apache-2.0
// O18: an unknown operator on an array; the call is last and may end the process.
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

func probe_Foundation_KVC_o18_unknown_operator(_ r: Recorder) {
    let a = NSArray(array: [Item(1), Item(2)])
    r.record("before", a.count)
    r.record("result_is_nil", a.value(forKeyPath: "@foo.n") == nil)
}
