// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_constant_NSLocalizedRecoverySuggestionErrorKey(_ r: Recorder) {
    let value: String = NSLocalizedRecoverySuggestionErrorKey
    _ = value
    r.record("compiled", true)
}
