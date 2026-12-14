// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_string_init_options(_ r: Recorder) {
    let _: String.Comparator = String.Comparator(options: [], locale: nil, order: .reverse)
    r.record("compiled", true)
}
