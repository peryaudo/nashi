// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_keyPath(_ r: Recorder) {
    let declaration: (NSSortDescriptor) -> AnyKeyPath? = { $0.keyPath }
    _ = declaration
    r.record("compiled", true)
}
