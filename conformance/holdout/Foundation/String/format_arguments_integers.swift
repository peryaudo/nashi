// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_arguments_integers(_ r: Recorder) {
    r.record("value", String(format: "%d+%d=%d", arguments: [2, 3, 5]))
}
