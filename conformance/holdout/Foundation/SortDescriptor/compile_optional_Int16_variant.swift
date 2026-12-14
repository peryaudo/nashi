// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func make(_ path: any KeyPath<NSObject, Int16?> & Sendable) -> SortDescriptor<NSObject> {
    SortDescriptor(path, order: .forward)
}

func probe_Foundation_SortDescriptor_compile_optional_Int16_variant(_ r: Recorder) {
    _ = make
    r.record("compiled", true)
}
