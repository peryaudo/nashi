// SPDX-License-Identifier: Apache-2.0
// B11: NSURL(string:) of a string with a space in the host, bridged to URL?.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b11_invalid_string_optional(_ r: Recorder) {
    let u = NSURL(string: "http://exa mple.com") as URL?
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
