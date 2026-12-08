// SPDX-License-Identifier: Apache-2.0
// F12: hasDirectoryPath of an empty reference against a directory base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f12_hasdir_empty_reference_directory_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    let n = NSURL(string: "", relativeTo: base)
    let u = URL(string: "", relativeTo: base)
    r.record("nsurl_isNil", n == nil)
    r.record("nsurl_hasDirectoryPath", n?.hasDirectoryPath)
    r.record("url_isNil", u == nil)
    r.record("url_hasDirectoryPath", u?.hasDirectoryPath)
}
