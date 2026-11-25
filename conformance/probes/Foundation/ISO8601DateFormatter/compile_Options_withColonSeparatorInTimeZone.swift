// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_Options_withColonSeparatorInTimeZone(_ r: Recorder) {
    let value: ISO8601DateFormatter.Options = ISO8601DateFormatter.Options.withColonSeparatorInTimeZone
    _ = value
    r.record("compiled", true)
}
