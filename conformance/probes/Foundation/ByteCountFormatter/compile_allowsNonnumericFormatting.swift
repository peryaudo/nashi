// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_allowsNonnumericFormatting(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<ByteCountFormatter, Bool> = \ByteCountFormatter.allowsNonnumericFormatting
    _ = path
    r.record("compiled", true)
}
