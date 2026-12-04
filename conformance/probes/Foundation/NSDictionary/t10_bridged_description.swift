// SPDX-License-Identifier: Apache-2.0
// T10: description of a dictionary bridged from ["b": 2, "a": 1]: the exact string.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_t10_bridged_description(_ r: Recorder) {
    let d = (["b": 2, "a": 1] as [String: Int]) as NSDictionary
    r.record("text", d.description)
}
