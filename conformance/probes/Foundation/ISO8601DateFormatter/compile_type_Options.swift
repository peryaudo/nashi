// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_type_Options(_ r: Recorder) {
    let type: ISO8601DateFormatter.Options.Type = ISO8601DateFormatter.Options.self
    _ = type
    r.record("compiled", true)
}
