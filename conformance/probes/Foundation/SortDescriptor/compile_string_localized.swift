// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_string_localized(_ r: Recorder) {
    let _: String.Comparator = .localized
    r.record("compiled", true)
}
