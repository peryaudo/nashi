// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSErrorPointer: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_NSErrorPointer(_ r: Recorder) {
    let p: NSErrorPointer = nil
    _ = p
    var e: NSError? = nil
    let q: NSErrorPointer = &e
    _ = q
    r.record("compiled", true)
}
