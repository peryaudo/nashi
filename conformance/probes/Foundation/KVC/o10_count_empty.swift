// SPDX-License-Identifier: Apache-2.0
// O10: @count of the empty array.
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

func probe_Foundation_KVC_o10_count_empty(_ r: Recorder) {
    let a = NSArray()
    r.record("count", a.value(forKeyPath: "@count") as? Int)
}
