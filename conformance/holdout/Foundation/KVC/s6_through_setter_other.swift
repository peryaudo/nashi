// SPDX-License-Identifier: Apache-2.0
// S6: an Int assigned by key runs the property observer.
import Foundation
import ProbeKit

private final class Meter: NSObject {
    var log: [String] = []
    @objc var total: Int = 0 { didSet { log.append("didSet:\(oldValue)>\(total)") } }
}

func probe_Foundation_KVC_s6_through_setter_other(_ r: Recorder) {
    let o = Meter()
    o.setValue(31, forKey: "total")
    r.record("log", o.log)
    r.record("total", o.total)
}
