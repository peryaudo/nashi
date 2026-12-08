// SPDX-License-Identifier: Apache-2.0
// X2: U+0000 in the path of init(scheme:host:path:). May end the process; alone.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x2_nul(_ r: Recorder) {
    let n = NSURL(scheme: "http", host: "example.com", path: "/a\u{0}b")
    r.record("isNil", n == nil)
    r.record("absoluteString", n?.absoluteString)
}
