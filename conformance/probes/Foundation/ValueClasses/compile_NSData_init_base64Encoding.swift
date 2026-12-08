// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(base64Encoding:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_base64Encoding(_ r: Recorder) {
    let f: (String) -> NSData? = { NSData(base64Encoding: $0) }
    _ = f
    r.record("compiled", true)
}
