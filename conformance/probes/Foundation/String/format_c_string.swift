// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_c_string(_ r: Recorder) {
    let value = "bytes".withCString { String(format: "[%s][%8s][%-8s][%.2s]", $0, $0, $0, $0) }
    r.record("value", value)
}
