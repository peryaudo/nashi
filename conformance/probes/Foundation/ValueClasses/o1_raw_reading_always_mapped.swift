// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.ReadingOptions.alwaysMapped.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_reading_always_mapped(_ r: Recorder) {
    r.record("raw", Int(NSData.ReadingOptions.alwaysMapped.rawValue))
}
