// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchiveTopLevelObjectWithData(_ r: Recorder) {
    let f: (Data) throws -> Any? = NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(_:)
    _ = f
    r.record("compiled", true)
}
