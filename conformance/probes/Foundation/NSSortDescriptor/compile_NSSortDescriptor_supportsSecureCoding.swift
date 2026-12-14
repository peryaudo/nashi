// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_supportsSecureCoding(_ r: Recorder) {
    let declaration: Bool = NSSortDescriptor.supportsSecureCoding
    _ = declaration
    r.record("compiled", true)
}
