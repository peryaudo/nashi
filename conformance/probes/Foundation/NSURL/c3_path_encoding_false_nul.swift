// SPDX-License-Identifier: Apache-2.0
// C3: U+0000 in the path of init(string:encodingInvalidCharacters:) with false. May end the process; alone.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c3_path_encoding_false_nul(_ r: Recorder) {
    let n = NSURL(string: "http://example.com/a\u{0}b", encodingInvalidCharacters: false)
    r.record("isNil", n == nil)
    r.record("absoluteString", n?.absoluteString)
}
