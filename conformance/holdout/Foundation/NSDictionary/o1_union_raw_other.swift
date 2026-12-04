// SPDX-License-Identifier: Apache-2.0
// O1: the rawValue of [.concurrent, .stable] of NSSortOptions.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_o1_union_raw_other(_ r: Recorder) {
    let options: NSSortOptions = [.concurrent, .stable]
    r.record("raw", options.rawValue)
}
