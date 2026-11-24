// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_no_rescan(_ r: Recorder) {
    r.record("value", "aba".replacingOccurrences(of: "a", with: "aa"))
}
