// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_rangeOfUser(_ r: Recorder) {
    let reference: KeyPath<URLComponents, Range<String.Index>?> = \.rangeOfUser
    _ = reference
    r.record("compiled", true)
}
