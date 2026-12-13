// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_c_string_width_and_precision(_ r: Recorder) {
    let value = "precision".withCString { String(format: "[%9.4s][%-9.4s]", $0, $0) }
    r.record("value", value)
}
