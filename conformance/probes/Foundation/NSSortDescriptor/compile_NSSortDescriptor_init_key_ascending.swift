// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_init_key_ascending(_ r: Recorder) {
    let declaration: (String?, Bool) -> NSSortDescriptor = NSSortDescriptor.init(key:ascending:)
    _ = declaration
    r.record("compiled", true)
}
