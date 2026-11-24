// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_user(_ r: Recorder) {
    let reference: KeyPath<URL, String?> = \URL.user
    _ = reference
    r.record("compiled", true)
}
