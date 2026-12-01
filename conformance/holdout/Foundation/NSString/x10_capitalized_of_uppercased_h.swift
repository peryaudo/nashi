// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x10_capitalized_of_uppercased_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("good night moon")
    r.record("capitalized", x.capitalized)
    r.record("equal", ns(x.uppercased).capitalized == x.capitalized)
}
