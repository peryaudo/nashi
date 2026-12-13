// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_setter_valid_scheme(_ r: Recorder) {
    let o = NSURLComponents(string: "http://h/")!
    o.scheme = "a1"
    r.record("scheme", o.scheme)
}
