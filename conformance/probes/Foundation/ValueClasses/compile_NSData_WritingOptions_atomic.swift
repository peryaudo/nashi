// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.WritingOptions.atomic: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_WritingOptions_atomic(_ r: Recorder) {
    let f: NSData.WritingOptions = .atomic
    _ = f
    r.record("compiled", true)
}
