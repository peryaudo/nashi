// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_reverse(_ r: Recorder) {
    let _: SortOrder = .reverse
    r.record("compiled", true)
}
