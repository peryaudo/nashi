// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_postcard_lettering_samples(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF IN 'postcard'")
    let objects: [Any?] = ["stc", "post", "card", "stamp"]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
