// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_string_init_standard(_ r: Recorder) {
    let _: String.Comparator = String.Comparator(.lexical)
    r.record("compiled", true)
}
