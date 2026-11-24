// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_basic(_ r: Recorder) {
    r.record("value", "one two one".replacingOccurrences(of: "one", with: "1"))
}
