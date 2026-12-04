// SPDX-License-Identifier: Apache-2.0
// T1: description of a native dictionary: the exact string.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_t1_description_empty(_ r: Recorder) {
    let d = NSDictionary()
    r.record("text", d.description)
}
