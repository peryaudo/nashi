// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_ascii_controls(_ r: Recorder) {
    r.record("value", "\t\u{7F}\u{0}".canBeConverted(to: .ascii))
}
