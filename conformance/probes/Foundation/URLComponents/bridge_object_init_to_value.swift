// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_bridge_object_init_to_value(_ r: Recorder) {
    let o = NSURLComponents()
    let v = o as URLComponents
    r.record("string", v.string)
    r.record("scheme", v.scheme)
    r.record("host", v.host)
    r.record("path", v.path)
    r.record("equalsEmpty", v == URLComponents())
}
