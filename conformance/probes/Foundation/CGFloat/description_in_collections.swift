// SPDX-License-Identifier: Apache-2.0
// The description of collections and optionals holding a CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_in_collections(_ r: Recorder) {
    r.record("array", [CGFloat(1), CGFloat(0.5)].description)
    r.record("optional", String(describing: Optional(CGFloat(2))))
    r.record("dictionary", [CGFloat(1.5): 1].description)
}
