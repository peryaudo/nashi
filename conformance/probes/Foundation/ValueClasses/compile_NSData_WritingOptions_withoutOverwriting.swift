// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.WritingOptions.withoutOverwriting: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_WritingOptions_withoutOverwriting(_ r: Recorder) {
    let f: NSData.WritingOptions = .withoutOverwriting
    _ = f
    r.record("compiled", true)
}
