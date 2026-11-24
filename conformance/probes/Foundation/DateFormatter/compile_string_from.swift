// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_string_from(_ r: Recorder) {
    let method: (DateFormatter) -> (Date) -> String = DateFormatter.string(from:)
    _ = method
    r.record("compiled", true)
}
