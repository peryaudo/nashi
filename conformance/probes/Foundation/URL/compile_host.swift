// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_host(_ r: Recorder) {
    let reference: KeyPath<URL, String?> = \URL.host
    _ = reference
    r.record("compiled", true)
}
