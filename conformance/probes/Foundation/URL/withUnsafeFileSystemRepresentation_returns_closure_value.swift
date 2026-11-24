// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_withUnsafeFileSystemRepresentation_returns_closure_value(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/abc") else {
        r.record("parsed", false)
        return
    }
    let n: Int = u.withUnsafeFileSystemRepresentation { $0.map { strlen($0) } ?? -1 }
    r.record("length", n)
}
