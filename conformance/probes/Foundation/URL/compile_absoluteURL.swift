// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_absoluteURL(_ r: Recorder) {
    let reference: KeyPath<URL, URL> = \URL.absoluteURL
    _ = reference
    r.record("compiled", true)
}
