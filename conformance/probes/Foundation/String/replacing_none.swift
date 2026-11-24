// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_none(_ r: Recorder) {
    r.record("value", "abc".replacingOccurrences(of: "x", with: "y"))
}
