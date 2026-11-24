// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_withUnsafeFileSystemRepresentation(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/a") else {
        r.record("parsed", false)
        return
    }
    func call<R>(_ u: URL, _ body: (UnsafePointer<Int8>?) throws -> R) rethrows -> R {
        try u.withUnsafeFileSystemRepresentation(body)
    }
    let n: Int = call(u) { $0 == nil ? 0 : 1 }
    _ = n
    r.record("compiled", true)
}
