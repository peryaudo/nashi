// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_arguments_positional(_ r: Recorder) {
    r.record("value", String(format: "%2$d/%1$d", arguments: [4, 3]))
}
