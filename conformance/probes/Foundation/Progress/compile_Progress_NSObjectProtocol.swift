// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_NSObjectProtocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_: T.Type) {}; require(Progress.self)
    r.record("compiled", true)
}
