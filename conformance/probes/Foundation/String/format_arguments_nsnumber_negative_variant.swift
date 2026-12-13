// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_arguments_nsnumber_negative_variant(_ r: Recorder) {
    r.record("negativeInt", String(format: "<%@>", NSNumber(value: -123)))
    r.record("negativeDouble", String(format: "<%@>", NSNumber(value: -0.5)))
    let arguments: [any CVarArg] = [NSNumber(value: -4), "z", NSNumber(value: 6)]
    r.record("array", String(format: "%@|%@|%@", arguments: arguments))
}
