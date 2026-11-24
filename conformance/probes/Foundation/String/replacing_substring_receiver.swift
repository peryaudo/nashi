// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_substring_receiver(_ r: Recorder) {
    let slice = "aa|aa|aa".dropFirst(3)
    r.record("value", slice.replacingOccurrences(of: "aa", with: "b"))
}
