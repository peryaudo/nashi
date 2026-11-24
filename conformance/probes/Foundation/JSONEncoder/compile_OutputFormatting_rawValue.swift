// SPDX-License-Identifier: Apache-2.0
// Compile probe: rawValue is a UInt that cannot be written.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_OutputFormatting_rawValue(_ r: Recorder) {
    let k: KeyPath<JSONEncoder.OutputFormatting, UInt> = \.rawValue
    r.record("writable", k is WritableKeyPath<JSONEncoder.OutputFormatting, UInt>)
}
