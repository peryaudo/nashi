// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_withUnsafeFileSystemRepresentation_file_encoded_space(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/my%20file") else {
        r.record("parsed", false)
        return
    }
    let text: String? = u.withUnsafeFileSystemRepresentation { $0.map { String(cString: $0) } }
    r.record("isNil", text == nil)
    r.record("text", text)
}
