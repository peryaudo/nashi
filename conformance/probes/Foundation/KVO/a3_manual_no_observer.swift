// SPDX-License-Identifier: Apache-2.0
// A manual pair on an object with no observer does nothing.
import Foundation
import ProbeKit

private final class Manual: NSObject {
    var a = 1
    var b = 2
    @objc var first: Int { a }
    @objc var second: Int { b }
    @objc dynamic var auto = 3
}

func probe_Foundation_KVO_a3_manual_no_observer(_ r: Recorder) {
    let m = Manual()
    m.willChangeValue(forKey: "first")
    m.a = 4
    m.didChangeValue(forKey: "first")
    r.record("value", m.first)
}
