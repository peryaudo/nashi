// SPDX-License-Identifier: Apache-2.0
// U7: a Swift property that is not @objc asked by key; the call is last and may end the process.
import Foundation
import ProbeKit

private final class P: NSObject {
    var plain = 1
}

func probe_Foundation_KVC_u7_plain_property(_ r: Recorder) {
    let o = P()
    r.record("own", o.plain)
    r.record("by_key", o.value(forKey: "plain") as? Int)
}
