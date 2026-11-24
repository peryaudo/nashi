// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_DirectoryHint_isDirectory_differs_from_notDirectory(_ r: Recorder) {
    let a: URL.DirectoryHint = .isDirectory
    let b: URL.DirectoryHint = .notDirectory
    r.record("equal", a == b)
    r.record("notEqual", a != b)
}
