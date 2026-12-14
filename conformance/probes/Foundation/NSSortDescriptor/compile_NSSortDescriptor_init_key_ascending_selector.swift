// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_init_key_ascending_selector(_ r: Recorder) {
    let declaration: (String?, Bool, Selector?) -> NSSortDescriptor = NSSortDescriptor.init(key:ascending:selector:)
    _ = declaration
    r.record("compiled", true)
}
