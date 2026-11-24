// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_withUnsafeFileSystemRepresentation_file_invalid_utf8(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/a%FFb") else {
        r.record("parsed", false)
        return
    }
    let text: String? = u.withUnsafeFileSystemRepresentation { $0.map { String(cString: $0) } }
    r.record("isNil", text == nil)
    r.record("text", text)
}
