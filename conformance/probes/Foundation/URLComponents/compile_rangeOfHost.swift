// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_rangeOfHost(_ r: Recorder) {
    let reference: KeyPath<URLComponents, Range<String.Index>?> = \.rangeOfHost
    _ = reference
    r.record("compiled", true)
}
