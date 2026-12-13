// SPDX-License-Identifier: Apache-2.0
// O11: @avg.n of the empty array.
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

func probe_Foundation_KVC_o11_avg_empty(_ r: Recorder) {
    let v = NSArray().value(forKeyPath: "@avg.n")
    r.record("is_nil", v == nil)
    r.record("as_double", v as? Double)
}
