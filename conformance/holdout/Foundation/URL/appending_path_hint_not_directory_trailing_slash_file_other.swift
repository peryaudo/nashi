// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_path_hint_not_directory_trailing_slash_file_other(_ r: Recorder) {
    guard let u = URL(string: "file:///probe/x") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(path: "y/", directoryHint: .notDirectory)
    r.record("absoluteString", v.absoluteString)
}
