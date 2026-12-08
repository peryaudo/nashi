// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.WritingOptions.atomic.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_writing_atomic(_ r: Recorder) {
    r.record("raw", Int(NSData.WritingOptions.atomic.rawValue))
}
