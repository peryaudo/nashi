// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_regexp(_ r: Recorder) {
    let predicate = NSPredicate(format: "a MATCHES b")
    let objects: [Any?] = [["a": "code7", "b": "code[0-9]"], ["a": "xcode7", "b": "code[0-9]"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
