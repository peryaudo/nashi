// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_string_from(_ r: Recorder) {
    let method: (ISO8601DateFormatter) -> (Date) -> String = ISO8601DateFormatter.string(from:)
    _ = method
    r.record("compiled", true)
}
