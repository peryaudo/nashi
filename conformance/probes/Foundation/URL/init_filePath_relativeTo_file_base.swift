// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_relativeTo_file_base(_ r: Recorder) {
    guard let base = URL(string: "file:///nashi/dir/file.txt") else {
        r.record("parsed", false)
        return
    }
    let u = URL(filePath: "other.txt", directoryHint: .notDirectory, relativeTo: base)
    r.record("relativeString", u.relativeString)
    r.record("baseURL", u.baseURL?.absoluteString)
    r.record("absoluteString", u.absoluteString)
}
