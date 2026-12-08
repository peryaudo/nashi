// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hash_filePath_relative_different_base(_ r: Recorder) {
    let aBase = URL(filePath: "/nashi/a/", directoryHint: .isDirectory)
    let bBase = URL(filePath: "/probe/b/", directoryHint: .isDirectory)
    let a = URL(filePath: "c", directoryHint: .notDirectory, relativeTo: aBase)
    let b = URL(filePath: "c", directoryHint: .notDirectory, relativeTo: bBase)
    r.record("equal", a == b)
    r.record("sameHashValue", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b]).count)
}
