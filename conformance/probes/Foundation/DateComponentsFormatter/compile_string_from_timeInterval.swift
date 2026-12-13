// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_string_from_timeInterval(_ r: Recorder) {
    let method: (DateComponentsFormatter) -> (TimeInterval) -> String? = DateComponentsFormatter.string(from:)
    _ = method
    r.record("compiled", true)
}
