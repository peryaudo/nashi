// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_CustomStringConvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_: T.Type) {}; require(Progress.self)
    r.record("compiled", true)
}
