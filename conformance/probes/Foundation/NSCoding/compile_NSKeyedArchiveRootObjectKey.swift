// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiveRootObjectKey: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiveRootObjectKey(_ r: Recorder) {
    let value: String = NSKeyedArchiveRootObjectKey
    _ = value
    r.record("compiled", true)
}
