// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(contentsOfFile:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_contentsOfFile(_ r: Recorder) {
    let f: (String) -> NSData? = { NSData(contentsOfFile: $0) }
    _ = f
    r.record("compiled", true)
}
