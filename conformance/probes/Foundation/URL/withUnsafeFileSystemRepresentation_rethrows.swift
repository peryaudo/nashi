// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_withUnsafeFileSystemRepresentation_rethrows(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/abc") else {
        r.record("parsed", false)
        return
    }
    struct Stop: Error {}
    var caught = false
    do {
        let n: Int = try u.withUnsafeFileSystemRepresentation { (_: UnsafePointer<Int8>?) -> Int in throw Stop() }
        _ = n
    } catch {
        caught = error is Stop
    }
    r.record("caught", caught)
}
