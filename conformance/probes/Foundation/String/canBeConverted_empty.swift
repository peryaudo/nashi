// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_empty(_ r: Recorder) {
    r.record("ascii", "".canBeConverted(to: .ascii))
    r.record("shiftJIS", "".canBeConverted(to: .shiftJIS))
}
