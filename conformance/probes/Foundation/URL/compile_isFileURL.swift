// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_isFileURL(_ r: Recorder) {
    let reference: KeyPath<URL, Bool> = \URL.isFileURL
    _ = reference
    r.record("compiled", true)
}
