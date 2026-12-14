// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_forward(_ r: Recorder) {
    let _: SortOrder = .forward
    r.record("compiled", true)
}
