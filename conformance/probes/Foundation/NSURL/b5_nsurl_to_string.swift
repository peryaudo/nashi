// SPDX-License-Identifier: Apache-2.0
// B5: a dynamic cast between URL and NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b5_nsurl_to_string(_ r: Recorder) {
    let any: Any = NSURL(string: "http://example.com")!
    r.record("isNil", (any as? String) == nil)
}
