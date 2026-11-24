// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_DirectoryHint_inferFromPath_differs_from_isDirectory(_ r: Recorder) {
    let a: URL.DirectoryHint = .inferFromPath
    let b: URL.DirectoryHint = .isDirectory
    r.record("equal", a == b)
    r.record("notEqual", a != b)
}
