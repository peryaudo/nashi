// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_dataRepresentation(_ r: Recorder) {
    let reference: KeyPath<URL, Data> = \URL.dataRepresentation
    _ = reference
    r.record("compiled", true)
}
