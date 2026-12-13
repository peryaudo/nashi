// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSExceptionName.rangeException: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSExceptionName_rangeException(_ r: Recorder) {
    let value: NSExceptionName = NSExceptionName.rangeException
    _ = value
    r.record("compiled", true)
}
