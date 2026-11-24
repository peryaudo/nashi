// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_fragment_percentEncoded(_ r: Recorder) {
    let reference: (URL) -> (Bool) -> String? = URL.fragment(percentEncoded:)
    _ = reference
    r.record("compiled", true)
}
