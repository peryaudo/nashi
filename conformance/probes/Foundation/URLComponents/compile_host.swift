// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_host(_ r: Recorder) {
    let reference: WritableKeyPath<URLComponents, String?> = \.host
    _ = reference
    r.record("compiled", true)
}
