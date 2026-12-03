// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSLocking_withLock(_ r: Recorder) {
    func call<L: NSLocking>(_ lock: L, _ body: () throws -> Int) rethrows -> Int { try lock.withLock(body) }
    let f: (NSLock, () throws -> Int) throws -> Int = call
    _ = f
    r.record("compiled", true)
}
