// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_bridge_object_copy_to_value(_ r: Recorder) {
    let c = URLComponents(string: "ftp://h/p?q#f")!
    let o = c as NSURLComponents
    let copied = o.copy(with: nil) as! NSURLComponents
    let v = copied as URLComponents
    r.record("string", v.string)
    r.record("equal", v == c)
}
