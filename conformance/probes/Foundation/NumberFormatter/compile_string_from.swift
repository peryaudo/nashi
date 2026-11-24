// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_string_from(_ r: Recorder) {
    let format: (NumberFormatter) -> (NSNumber) -> String? = NumberFormatter.string(from:)
    _ = format
    r.record("compiled", true)
}
