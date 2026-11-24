// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_case_insensitive(_ r: Recorder) {
    r.record("value", "HELlo".commonPrefix(with: "help", options: .caseInsensitive))
    r.record("reversed", "help".commonPrefix(with: "HELlo", options: .caseInsensitive))
}
