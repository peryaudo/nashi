// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.SearchOptions.backwards in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_SearchOptions_backwards_other(_ r: Recorder) {
    let f: NSData.SearchOptions = [.backwards, .anchored]
    _ = f
    r.record("compiled", true)
}
