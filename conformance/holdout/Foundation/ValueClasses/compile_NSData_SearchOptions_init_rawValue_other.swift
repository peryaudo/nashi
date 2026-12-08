// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.SearchOptions.init(rawValue:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_SearchOptions_init_rawValue_other(_ r: Recorder) {
    let f: (UInt) -> NSData.SearchOptions = NSData.SearchOptions.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
