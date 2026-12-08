// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.dataWithContentsOfMappedFile(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_dataWithContentsOfMappedFile(_ r: Recorder) {
    let f: (String) -> Any? = { NSData.dataWithContentsOfMappedFile($0) }
    _ = f
    r.record("compiled", true)
}
