// SPDX-License-Identifier: Apache-2.0
// G7: a longer key finds a method with the get prefix.
import Foundation
import ProbeKit

private final class Source: NSObject {
    @objc func getTitle() -> String { "from-get" }
}

func probe_Foundation_KVC_g10_get_prefix_other(_ r: Recorder) {
    r.record("value", Source().value(forKey: "title") as? String)
}
