// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_empty_replacement(_ r: Recorder) {
    r.record("value", "a-b-c".replacingOccurrences(of: "-", with: ""))
}
