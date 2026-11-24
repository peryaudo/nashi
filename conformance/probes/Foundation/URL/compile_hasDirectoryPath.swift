// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_hasDirectoryPath(_ r: Recorder) {
    let reference: KeyPath<URL, Bool> = \URL.hasDirectoryPath
    _ = reference
    r.record("compiled", true)
}
