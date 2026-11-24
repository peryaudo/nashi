// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_overlapping(_ r: Recorder) {
    r.record("value", "aaaaa".replacingOccurrences(of: "aa", with: "b"))
}
