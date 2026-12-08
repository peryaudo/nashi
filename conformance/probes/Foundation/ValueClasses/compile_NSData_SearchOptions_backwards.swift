// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.SearchOptions.backwards: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_SearchOptions_backwards(_ r: Recorder) {
    let f: NSData.SearchOptions = .backwards
    _ = f
    r.record("compiled", true)
}
