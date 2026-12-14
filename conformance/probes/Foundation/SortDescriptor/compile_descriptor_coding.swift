// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func encode(_ value: SortDescriptor<Int>, with encoder: any Encoder) throws {
    try value.encode(to: encoder)
}

private func decode(_ decoder: any Decoder) throws -> SortDescriptor<Int> {
    try SortDescriptor(from: decoder)
}

func probe_Foundation_SortDescriptor_compile_descriptor_coding(_ r: Recorder) {
    _ = encode
    _ = decode
    r.record("compiled", true)
}
