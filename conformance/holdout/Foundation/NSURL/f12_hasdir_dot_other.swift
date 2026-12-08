// SPDX-License-Identifier: Apache-2.0
// F12: isFileURL and hasDirectoryPath from NSURL and from URL of the same text.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f12_hasdir_dot_other(_ r: Recorder) {
    let text = "http://example.org/x/."
    guard let n = NSURL(string: text) else {
        r.record("unwrapped_n", false)
        return
    }
    guard let u = URL(string: text) else {
        r.record("unwrapped_u", false)
        return
    }
    r.record("nsurl_isFileURL", n.isFileURL)
    r.record("nsurl_hasDirectoryPath", n.hasDirectoryPath)
    r.record("url_isFileURL", u.isFileURL)
    r.record("url_hasDirectoryPath", u.hasDirectoryPath)
}
