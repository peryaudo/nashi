// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_standard_lexical(_ r: Recorder) {
    let _: String.StandardComparator = .lexical
    r.record("compiled", true)
}
