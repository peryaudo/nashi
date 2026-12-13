// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSErrorPointer: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_NSErrorPointer(_ r: Recorder) {
    let p: NSErrorPointer = nil
    _ = p
    func take(_ q: NSErrorPointer) {}
    var e: NSError? = nil
    take(&e)
    r.record("compiled", true)
}
