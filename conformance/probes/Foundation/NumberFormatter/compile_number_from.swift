// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_number_from(_ r: Recorder) {
    let parse: (NumberFormatter) -> (String) -> NSNumber? = NumberFormatter.number(from:)
    _ = parse
    r.record("compiled", true)
}
