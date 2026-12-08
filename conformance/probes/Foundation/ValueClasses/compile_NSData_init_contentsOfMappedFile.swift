// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(contentsOfMappedFile:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_contentsOfMappedFile(_ r: Recorder) {
    let f: (String) -> NSData? = { NSData(contentsOfMappedFile: $0) }
    _ = f
    r.record("compiled", true)
}
