// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_localizedRecoverySuggestion(_ r: Recorder) {
    let path: KeyPath<NSError, String?> = \NSError.localizedRecoverySuggestion
    _ = path
    r.record("compiled", true)
}
