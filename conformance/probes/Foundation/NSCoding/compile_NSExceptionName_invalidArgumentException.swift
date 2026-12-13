// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSExceptionName.invalidArgumentException: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSExceptionName_invalidArgumentException(_ r: Recorder) {
    let value: NSExceptionName = NSExceptionName.invalidArgumentException
    _ = value
    r.record("compiled", true)
}
