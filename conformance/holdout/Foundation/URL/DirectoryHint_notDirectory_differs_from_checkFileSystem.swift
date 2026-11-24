// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_DirectoryHint_notDirectory_differs_from_checkFileSystem(_ r: Recorder) {
    let a: URL.DirectoryHint = .notDirectory
    let b: URL.DirectoryHint = .checkFileSystem
    r.record("equal", a == b)
    r.record("notEqual", a != b)
}
