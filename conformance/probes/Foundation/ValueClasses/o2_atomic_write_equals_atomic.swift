// SPDX-License-Identifier: Apache-2.0
// O2: NSData.WritingOptions.atomicWrite == .atomic.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o2_atomic_write_equals_atomic(_ r: Recorder) {
    r.record("equal", NSData.WritingOptions.atomicWrite == NSData.WritingOptions.atomic)
}
