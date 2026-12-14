// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func make(_ path: any KeyPath<NSObject, String?> & Sendable) -> SortDescriptor<NSObject> {
    SortDescriptor(path, comparator: .lexical, order: .reverse)
}

func probe_Foundation_SortDescriptor_compile_descriptor_NSObject_optional_string_order(_ r: Recorder) {
    _ = make
    r.record("compiled", true)
}
