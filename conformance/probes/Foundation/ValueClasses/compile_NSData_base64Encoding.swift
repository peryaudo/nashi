// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.base64Encoding(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_base64Encoding(_ r: Recorder) {
    let f: (NSData) -> String = { $0.base64Encoding() }
    _ = f
    r.record("compiled", true)
}
