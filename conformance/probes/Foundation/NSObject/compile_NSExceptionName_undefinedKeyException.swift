// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSExceptionName.undefinedKeyException: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSExceptionName_undefinedKeyException(_ r: Recorder) {
    let f: NSExceptionName = NSExceptionName.undefinedKeyException
    _ = f
    r.record("compiled", true)
}
