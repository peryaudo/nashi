// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSExceptionName.invalidArchiveOperationException: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSExceptionName_invalidArchiveOperationException(_ r: Recorder) {
    let value: NSExceptionName = NSExceptionName.invalidArchiveOperationException
    _ = value
    r.record("compiled", true)
}
