// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_url(_ r: Recorder) {
    let reference: KeyPath<URLComponents, URL?> = \.url
    _ = reference
    r.record("compiled", true)
}
