// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_percentEncodedUser(_ r: Recorder) {
    let reference: WritableKeyPath<URLComponents, String?> = \.percentEncodedUser
    _ = reference
    r.record("compiled", true)
}
