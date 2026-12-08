// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.SearchOptions.anchored: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_SearchOptions_anchored(_ r: Recorder) {
    let f: NSData.SearchOptions = .anchored
    _ = f
    r.record("compiled", true)
}
