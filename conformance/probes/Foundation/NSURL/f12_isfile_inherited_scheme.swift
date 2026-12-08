// SPDX-License-Identifier: Apache-2.0
// F12: isFileURL of a relative URL whose base is a file URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f12_isfile_inherited_scheme(_ r: Recorder) {
    guard let base = URL(string: "file:///nashi/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "b", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    guard let u = URL(string: "b", relativeTo: base) else {
        r.record("unwrapped_u", false)
        return
    }
    r.record("nsurl_isFileURL", n.isFileURL)
    r.record("url_isFileURL", u.isFileURL)
}
