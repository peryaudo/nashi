// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_rangeOfPort(_ r: Recorder) {
    let reference: KeyPath<URLComponents, Range<String.Index>?> = \.rangeOfPort
    _ = reference
    r.record("compiled", true)
}
