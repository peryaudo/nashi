// SPDX-License-Identifier: Apache-2.0
// CountStyle cases compare and hash as distinct values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_countStyle_equality_hashing(_ r: Recorder) {
    let cases: [ByteCountFormatter.CountStyle] = [.file, .memory, .decimal, .binary]
    r.record("distinct", Set(cases + cases).count)
    r.record("fileIsDecimal", ByteCountFormatter.CountStyle.file == .decimal)
    r.record("memoryIsBinary", ByteCountFormatter.CountStyle.memory == .binary)
}
