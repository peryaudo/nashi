// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.systemVersion: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_systemVersion(_ r: Recorder) {
    let path: KeyPath<NSCoder, UInt32> = \NSCoder.systemVersion
    _ = path
    r.record("compiled", true)
}
