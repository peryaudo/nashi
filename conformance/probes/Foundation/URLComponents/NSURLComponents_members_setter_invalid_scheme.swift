// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_setter_invalid_scheme(_ r: Recorder) {
    let o = NSURLComponents(string: "http://h/")!
    let before = o.scheme
    o.scheme = "1a"
    r.record("before", before)
    r.record("after", o.scheme)
}
