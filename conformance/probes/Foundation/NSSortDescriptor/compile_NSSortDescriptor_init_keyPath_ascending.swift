// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_init_keyPath_ascending(_ r: Recorder) {
    let declaration: (KeyPath<NSString, Int>, Bool) -> NSSortDescriptor = NSSortDescriptor.init(keyPath:ascending:)
    _ = declaration
    r.record("compiled", true)
}
