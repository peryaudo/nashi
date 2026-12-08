// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.subdata(with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_subdata_with(_ r: Recorder) {
    let f: (NSData, NSRange) -> Data = { $0.subdata(with: $1) }
    _ = f
    r.record("compiled", true)
}
