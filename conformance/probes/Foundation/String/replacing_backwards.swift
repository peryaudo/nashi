// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_backwards(_ r: Recorder) {
    r.record("forwards", "aaaaa".replacingOccurrences(of: "aa", with: "b"))
    r.record("backwards", "aaaaa".replacingOccurrences(of: "aa", with: "b", options: .backwards))
}
