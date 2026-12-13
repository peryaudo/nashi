// SPDX-License-Identifier: Apache-2.0
// P3: arguments holds at least the executable name; the first is non-empty.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p3_arguments_nonempty(_ r: Recorder) {
    let a = ProcessInfo.processInfo.arguments
    r.record("nonempty", !a.isEmpty)
    r.record("first_nonempty", !(a.first ?? "").isEmpty)
}
