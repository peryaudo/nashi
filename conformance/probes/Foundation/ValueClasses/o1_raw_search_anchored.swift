// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.SearchOptions.anchored.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_search_anchored(_ r: Recorder) {
    r.record("raw", Int(NSData.SearchOptions.anchored.rawValue))
}
