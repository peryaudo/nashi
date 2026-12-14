// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_encode_with(_ r: Recorder) {
    let declaration: (NSSortDescriptor, NSCoder) -> Void = { $0.encode(with: $1) }
    _ = declaration
    r.record("compiled", true)
}
