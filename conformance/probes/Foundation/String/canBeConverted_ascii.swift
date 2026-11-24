// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_ascii(_ r: Recorder) {
    r.record("plain", "plain text".canBeConverted(to: .ascii))
    r.record("accent", "caf\u{E9}".canBeConverted(to: .ascii))
}
