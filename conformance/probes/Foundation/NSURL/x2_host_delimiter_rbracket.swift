// SPDX-License-Identifier: Apache-2.0
// X2: init(scheme:host:path:) with the delimiter U+005D inside the host. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x2_host_delimiter_rbracket(_ r: Recorder) {
    let n = NSURL(scheme: "http", host: "a\u{5D}b.example", path: "/p")
    r.record("isNil", n == nil)
    let s: String? = n?.absoluteString
    r.record("absoluteString", s)
}
