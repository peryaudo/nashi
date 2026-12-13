// SPDX-License-Identifier: Apache-2.0
// S6: the value goes through the property setter.
import Foundation
import ProbeKit

private final class Watch: NSObject {
    var log: [String] = []
    @objc var s: String = "" { didSet { log.append("didSet:" + s) } }
}

func probe_Foundation_KVC_s6_through_setter(_ r: Recorder) {
    let o = Watch()
    o.setValue("v", forKey: "s")
    r.record("log", o.log)
    r.record("s", o.s)
}
