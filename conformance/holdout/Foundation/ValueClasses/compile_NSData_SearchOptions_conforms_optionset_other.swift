// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.SearchOptions:OptionSet in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_SearchOptions_conforms_optionset_other(_ r: Recorder) {
    let f: [any OptionSet.Type] = [NSData.SearchOptions.self]
    r.record("count", f.count)
}
