// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_resolve_base_file_directory(_ r: Recorder) {
    guard let base = URL(string: "file:///nashi/dir/") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "sub/file.txt", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("absoluteString", u.absoluteString)
}
