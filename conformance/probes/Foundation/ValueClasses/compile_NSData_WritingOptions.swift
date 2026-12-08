// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.WritingOptions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_WritingOptions(_ r: Recorder) {
    let f: NSData.WritingOptions = []
    _ = f
    r.record("compiled", true)
}
