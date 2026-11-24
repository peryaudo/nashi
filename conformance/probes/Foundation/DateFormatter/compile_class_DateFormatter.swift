// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_class_DateFormatter(_ r: Recorder) {
    let type: DateFormatter.Type = DateFormatter.self
    _ = type
    let parent: Formatter.Type = DateFormatter.self
    _ = parent
    let make: () -> DateFormatter = DateFormatter.init
    _ = make
    r.record("compiled", true)
}
