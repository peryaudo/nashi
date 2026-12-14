// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_init_keyPath_ascending_comparator(_ r: Recorder) {
    let declaration: (KeyPath<NSString, Int>, Bool, @escaping Comparator) -> NSSortDescriptor = NSSortDescriptor.init(keyPath:ascending:comparator:)
    _ = declaration
    r.record("compiled", true)
}
