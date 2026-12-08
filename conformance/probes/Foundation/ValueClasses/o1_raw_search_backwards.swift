// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.SearchOptions.backwards.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_search_backwards(_ r: Recorder) {
    r.record("raw", Int(NSData.SearchOptions.backwards.rawValue))
}
