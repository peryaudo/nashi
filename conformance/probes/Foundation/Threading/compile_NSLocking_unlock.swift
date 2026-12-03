// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSLocking_unlock(_ r: Recorder) {
    func bind<L: NSLocking>(_ type: L.Type) -> (L) -> () -> Void { L.unlock }
    let f: (NSLock) -> () -> Void = bind(NSLock.self)
    _ = f
    r.record("compiled", true)
}
