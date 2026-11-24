// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_string(_ r: Recorder) {
    let reference: KeyPath<URLComponents, String?> = \.string
    _ = reference
    r.record("compiled", true)
}
