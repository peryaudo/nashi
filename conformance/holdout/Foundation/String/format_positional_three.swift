// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_positional_three(_ r: Recorder) {
    r.record("value", String(format: "%3$@-%1$@-%2$@", "a", "b", "c"))
}
