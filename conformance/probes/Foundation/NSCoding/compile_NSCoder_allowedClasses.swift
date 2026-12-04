// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.allowedClasses: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_allowedClasses(_ r: Recorder) {
    let path: KeyPath<NSCoder, Set<AnyHashable>?> = \NSCoder.allowedClasses
    _ = path
    r.record("compiled", true)
}
