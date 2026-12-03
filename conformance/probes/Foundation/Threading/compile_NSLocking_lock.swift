// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSLocking_lock(_ r: Recorder) {
    func bind<L: NSLocking>(_ type: L.Type) -> (L) -> () -> Void { L.lock }
    let f: (NSLock) -> () -> Void = bind(NSLock.self)
    _ = f
    r.record("compiled", true)
}
