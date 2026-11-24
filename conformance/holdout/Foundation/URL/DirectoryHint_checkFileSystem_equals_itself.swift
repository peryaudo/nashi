// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_DirectoryHint_checkFileSystem_equals_itself(_ r: Recorder) {
    let a: URL.DirectoryHint = .checkFileSystem
    let b: URL.DirectoryHint = .checkFileSystem
    r.record("equal", a == b)
    r.record("sameHashValue", a.hashValue == b.hashValue)
}
