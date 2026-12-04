// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.outputFormat: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_outputFormat(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NSKeyedArchiver, PropertyListSerialization.PropertyListFormat> = \NSKeyedArchiver.outputFormat
    _ = path
    r.record("compiled", true)
}
