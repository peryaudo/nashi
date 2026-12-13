// SPDX-License-Identifier: Apache-2.0
// D5: setValuesForKeys calls the setter once per pair; an empty dictionary calls none.
import Foundation
import ProbeKit

private final class Logged: NSObject {
    var log: [String] = []
    @objc func setA(_ v: Any?) { log.append("a") }
    @objc func setB(_ v: Any?) { log.append("b") }
}

func probe_Foundation_KVC_d5_set_values_log(_ r: Recorder) {
    let o = Logged()
    o.setValuesForKeys([:])
    r.record("empty_log", o.log)
    o.setValuesForKeys(["a": 1, "b": 2])
    r.record("sorted_log", o.log.sorted())
}
