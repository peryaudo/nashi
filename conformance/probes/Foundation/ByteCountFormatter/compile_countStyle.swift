// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_countStyle(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<ByteCountFormatter, ByteCountFormatter.CountStyle> = \ByteCountFormatter.countStyle
    _ = path
    r.record("compiled", true)
}
