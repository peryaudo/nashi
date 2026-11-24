// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_standardize(_ r: Recorder) {
    let reference: (inout URL) -> Void = { $0.standardize() }
    _ = reference
    r.record("compiled", true)
}
