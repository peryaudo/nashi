// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.range(of:options:in:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_range_of_options_in_other(_ r: Recorder) {
    let f: (NSData) -> (Data, NSData.SearchOptions, NSRange) -> NSRange = NSData.range(of:options:in:)
    _ = f
    r.record("compiled", true)
}
