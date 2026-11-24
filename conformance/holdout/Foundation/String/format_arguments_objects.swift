// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_arguments_objects(_ r: Recorder) {
    let arguments: [any CVarArg] = ["x", NSNumber(value: 9)]
    r.record("value", String(format: "%@=%@", arguments: arguments))
}
