// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_DirectoryHint_checkFileSystem(_ r: Recorder) {
    let reference: URL.DirectoryHint = URL.DirectoryHint.checkFileSystem
    _ = reference
    r.record("compiled", true)
}
