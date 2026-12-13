// SPDX-License-Identifier: Apache-2.0
// O10: @count of one element.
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

func probe_Foundation_KVC_o10_count_other(_ r: Recorder) {
    let a = NSArray(array: [Item(5)])
    r.record("count", a.value(forKeyPath: "@count") as? Int)
}
