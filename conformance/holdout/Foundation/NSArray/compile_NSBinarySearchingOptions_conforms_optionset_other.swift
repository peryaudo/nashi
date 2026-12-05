// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions:OptionSet, in another form than the public probe compile_NSBinarySearchingOptions_conforms_optionset.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions_conforms_optionset_other(_ r: Recorder) {
    let s: any OptionSet = NSBinarySearchingOptions.firstEqual
    _ = s
    r.record("compiled", true)
}
