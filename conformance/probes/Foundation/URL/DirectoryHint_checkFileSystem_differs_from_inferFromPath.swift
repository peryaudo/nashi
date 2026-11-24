// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_DirectoryHint_checkFileSystem_differs_from_inferFromPath(_ r: Recorder) {
    let a: URL.DirectoryHint = .checkFileSystem
    let b: URL.DirectoryHint = .inferFromPath
    r.record("equal", a == b)
    r.record("notEqual", a != b)
}
