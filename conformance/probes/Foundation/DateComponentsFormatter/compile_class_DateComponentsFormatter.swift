// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_class_DateComponentsFormatter(_ r: Recorder) {
    let type: Formatter.Type = DateComponentsFormatter.self
    _ = type
    r.record("compiled", true)
}
