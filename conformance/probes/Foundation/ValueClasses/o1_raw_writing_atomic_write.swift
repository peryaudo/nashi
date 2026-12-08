// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.WritingOptions.atomicWrite.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_writing_atomic_write(_ r: Recorder) {
    r.record("raw", Int(NSData.WritingOptions.atomicWrite.rawValue))
}
