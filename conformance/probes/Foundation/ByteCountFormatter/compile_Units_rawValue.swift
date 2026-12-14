// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_Units_rawValue(_ r: Recorder) {
    let path: KeyPath<ByteCountFormatter.Units, UInt> = \ByteCountFormatter.Units.rawValue
    _ = path
    r.record("compiled", true)
}
