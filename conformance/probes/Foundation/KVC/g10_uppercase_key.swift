// SPDX-License-Identifier: Apache-2.0
// G7: key URL asks for the property URL.
import Foundation
import ProbeKit

private final class Up: NSObject {
    @objc var URL: String = "u"
}

func probe_Foundation_KVC_g10_uppercase_key(_ r: Recorder) {
    let o = Up()
    r.record("value", o.value(forKey: "URL") as? String)
}
