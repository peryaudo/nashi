// SPDX-License-Identifier: Apache-2.0
// O12: @max.n of the empty array.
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

func probe_Foundation_KVC_o12_max_empty(_ r: Recorder) {
    let v = NSArray().value(forKeyPath: "@max.n")
    r.record("is_nil", v == nil)
    r.record("as_int", v as? Int)
}
