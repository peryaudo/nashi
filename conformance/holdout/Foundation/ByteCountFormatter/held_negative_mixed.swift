// SPDX-License-Identifier: Apache-2.0
// Negative counts in file and memory styles.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_negative_mixed(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .file
    let fileCounts: [Int64] = [-7, -2048, -45_600_000]
    r.record("file", fileCounts.map { f.string(fromByteCount: $0) })
    f.countStyle = .memory
    let memoryCounts: [Int64] = [-7, -2048, -45_600_000]
    r.record("memory", memoryCounts.map { f.string(fromByteCount: $0) })
}
