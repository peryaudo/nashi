// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_DirectoryHint_inferFromPath_equals_itself(_ r: Recorder) {
    let a: URL.DirectoryHint = .inferFromPath
    let b: URL.DirectoryHint = .inferFromPath
    r.record("equal", a == b)
    r.record("sameHashValue", a.hashValue == b.hashValue)
}
