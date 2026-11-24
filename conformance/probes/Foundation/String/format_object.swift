// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_object(_ r: Recorder) {
    r.record("string", String(format: "<%@>", "text"))
    r.record("number", String(format: "<%@>", NSNumber(value: 42)))
}
