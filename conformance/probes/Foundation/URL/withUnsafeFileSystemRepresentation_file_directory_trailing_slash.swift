// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_withUnsafeFileSystemRepresentation_file_directory_trailing_slash(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/dir/") else {
        r.record("parsed", false)
        return
    }
    let text: String? = u.withUnsafeFileSystemRepresentation { $0.map { String(cString: $0) } }
    r.record("isNil", text == nil)
    r.record("text", text)
}
