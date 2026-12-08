// SPDX-License-Identifier: Apache-2.0
// B9: the object NSURL(string:) gives for the empty string, bridged to URL. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b9_empty_object_as_url(_ r: Recorder) {
    let n = NSURL(string: "")
    r.record("isNil", n == nil)
    if let n {
        let u = n as URL
        let again = n as URL
        r.record("relativeString", u.relativeString)
        r.record("absoluteString", u.absoluteString)
        r.record("equal", u == again)
    }
}
