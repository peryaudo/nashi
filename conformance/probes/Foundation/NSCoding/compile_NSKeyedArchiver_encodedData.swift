// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.encodedData: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_encodedData(_ r: Recorder) {
    let path: KeyPath<NSKeyedArchiver, Data> = \NSKeyedArchiver.encodedData
    _ = path
    r.record("compiled", true)
}
