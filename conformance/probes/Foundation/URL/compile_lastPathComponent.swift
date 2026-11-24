// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_lastPathComponent(_ r: Recorder) {
    let reference: KeyPath<URL, String> = \URL.lastPathComponent
    _ = reference
    r.record("compiled", true)
}
