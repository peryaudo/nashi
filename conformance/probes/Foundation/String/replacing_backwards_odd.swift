// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_backwards_odd(_ r: Recorder) {
    r.record("value", "xxx".replacingOccurrences(of: "xx", with: "y", options: .backwards))
}
