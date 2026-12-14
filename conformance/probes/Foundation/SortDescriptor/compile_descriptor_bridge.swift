// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func convert(_ descriptor: NSSortDescriptor) -> SortDescriptor<NSObject>? {
    SortDescriptor(descriptor, comparing: NSObject.self)
}

func probe_Foundation_SortDescriptor_compile_descriptor_bridge(_ r: Recorder) {
    _ = convert
    r.record("compiled", true)
}
