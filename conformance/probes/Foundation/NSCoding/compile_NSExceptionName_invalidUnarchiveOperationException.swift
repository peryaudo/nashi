// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSExceptionName.invalidUnarchiveOperationException: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSExceptionName_invalidUnarchiveOperationException(_ r: Recorder) {
    let value: NSExceptionName = NSExceptionName.invalidUnarchiveOperationException
    _ = value
    r.record("compiled", true)
}
