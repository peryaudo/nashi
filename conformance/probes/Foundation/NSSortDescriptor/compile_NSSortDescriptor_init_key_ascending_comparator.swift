// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_init_key_ascending_comparator(_ r: Recorder) {
    let declaration: (String?, Bool, @escaping Comparator) -> NSSortDescriptor = NSSortDescriptor.init(key:ascending:comparator:)
    _ = declaration
    r.record("compiled", true)
}
