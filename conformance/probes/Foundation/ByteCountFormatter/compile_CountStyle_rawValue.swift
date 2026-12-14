// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_CountStyle_rawValue(_ r: Recorder) {
    let path: KeyPath<ByteCountFormatter.CountStyle, Int> = \ByteCountFormatter.CountStyle.rawValue
    _ = path
    r.record("compiled", true)
}
