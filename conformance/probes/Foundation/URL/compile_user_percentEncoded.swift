// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_user_percentEncoded(_ r: Recorder) {
    let reference: (URL) -> (Bool) -> String? = URL.user(percentEncoded:)
    _ = reference
    r.record("compiled", true)
}
