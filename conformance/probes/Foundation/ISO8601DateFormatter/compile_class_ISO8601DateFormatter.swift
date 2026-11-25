// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_class_ISO8601DateFormatter(_ r: Recorder) {
    let type: ISO8601DateFormatter.Type = ISO8601DateFormatter.self
    _ = type
    let parent: Formatter.Type = ISO8601DateFormatter.self
    _ = parent
    r.record("compiled", true)
}
