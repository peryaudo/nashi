// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileSystemRepresentation_relativeTo_base(_ r: Recorder) {
    guard let base = URL(string: "file:///nashi/dir/") else {
        r.record("parsed", false)
        return
    }
    let u = "sub/leaf".withCString { URL(fileURLWithFileSystemRepresentation: $0, isDirectory: false, relativeTo: base) }
    r.record("relativeString", u.relativeString)
    r.record("baseURL", u.baseURL?.absoluteString)
    r.record("absoluteString", u.absoluteString)
}
