// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_withUnsafeFileSystemRepresentation_relative_to_file_base(_ r: Recorder) {
    guard let base = URL(string: "file:///nashi/a/b") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "c/d", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let text: String? = u.withUnsafeFileSystemRepresentation { $0.map { String(cString: $0) } }
    r.record("isNil", text == nil)
    r.record("text", text)
}
