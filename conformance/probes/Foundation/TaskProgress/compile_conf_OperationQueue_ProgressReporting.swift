// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

func probe_Foundation_TaskProgress_compile_conf_OperationQueue_ProgressReporting(_ r: Recorder) {
    func require<T: ProgressReporting>(_: T.Type) {}
    require(OperationQueue.self)
    r.record("compiled", true)
}
