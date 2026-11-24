// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_c_string_precision(_ r: Recorder) {
    let value = "truncate".withCString { String(format: "[%.4s][%10.3s]", $0, $0) }
    r.record("value", value)
}
