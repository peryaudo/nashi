// SPDX-License-Identifier: Apache-2.0
// O1: the rawValue of [.concurrent, .reverse] of NSEnumerationOptions.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_o1_union_raw(_ r: Recorder) {
    let options: NSEnumerationOptions = [.concurrent, .reverse]
    r.record("raw", options.rawValue)
}
