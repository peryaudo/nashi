// SPDX-License-Identifier: Apache-2.0
// O10: @count with a right path.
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

func probe_Foundation_KVC_o10_count_right_path(_ r: Recorder) {
    let a = NSArray(array: [Item(1), Item(2), Item(3)])
    r.record("count", a.value(forKeyPath: "@count.n") as? Int)
}
