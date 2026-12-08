// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.ReadingOptions.mappedIfSafe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_reading_mapped_if_safe(_ r: Recorder) {
    r.record("raw", Int(NSData.ReadingOptions.mappedIfSafe.rawValue))
}
