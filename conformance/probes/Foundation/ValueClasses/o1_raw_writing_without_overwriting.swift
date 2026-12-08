// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.WritingOptions.withoutOverwriting.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_writing_without_overwriting(_ r: Recorder) {
    r.record("raw", Int(NSData.WritingOptions.withoutOverwriting.rawValue))
}
