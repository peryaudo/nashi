// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_no_specifiers(_ r: Recorder) {
    r.record("value", String(format: "plain text"))
}
