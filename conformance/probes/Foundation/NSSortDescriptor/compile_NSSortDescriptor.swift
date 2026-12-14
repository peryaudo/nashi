// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor(_ r: Recorder) {
    let declaration: AnyObject.Type = NSSortDescriptor.self
    _ = declaration
    r.record("compiled", true)
}
