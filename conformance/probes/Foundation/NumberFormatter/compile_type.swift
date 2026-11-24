// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_type(_ r: Recorder) {
    let type: NumberFormatter.Type = NumberFormatter.self
    _ = type
    let parent: Formatter.Type = NumberFormatter.self
    _ = parent
    let make: () -> NumberFormatter = NumberFormatter.init
    _ = make
    r.record("compiled", true)
}
