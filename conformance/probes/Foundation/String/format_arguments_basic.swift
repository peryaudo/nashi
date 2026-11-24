// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_arguments_basic(_ r: Recorder) {
    let arguments: [any CVarArg] = [3, "pears"]
    r.record("value", String(format: "%d %@", arguments: arguments))
}
