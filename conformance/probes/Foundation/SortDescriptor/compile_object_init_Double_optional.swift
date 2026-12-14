// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func make(_ path: any KeyPath<NSObject, Double?> & Sendable) -> SortDescriptor<NSObject> {
    SortDescriptor(path, order: .reverse)
}

func probe_Foundation_SortDescriptor_compile_object_init_Double_optional(_ r: Recorder) {
    _ = make
    r.record("compiled", true)
}
