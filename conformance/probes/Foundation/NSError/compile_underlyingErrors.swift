// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_underlyingErrors(_ r: Recorder) {
    let path: KeyPath<NSError, [any Error]> = \NSError.underlyingErrors
    _ = path
    r.record("compiled", true)
}
