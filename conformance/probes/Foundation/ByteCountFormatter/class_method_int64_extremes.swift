// SPDX-License-Identifier: Apache-2.0
// The class method at the largest counts.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_class_method_int64_extremes(_ r: Recorder) {
    r.record("max", ByteCountFormatter.string(fromByteCount: Int64.max, countStyle: .file))
    r.record("negativeMax", ByteCountFormatter.string(fromByteCount: -Int64.max, countStyle: .memory))
}
