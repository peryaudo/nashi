// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_DirectoryHint_notDirectory_equals_itself(_ r: Recorder) {
    let a: URL.DirectoryHint = .notDirectory
    let b: URL.DirectoryHint = .notDirectory
    r.record("equal", a == b)
    r.record("sameHashValue", a.hashValue == b.hashValue)
}
