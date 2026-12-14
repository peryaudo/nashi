// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_contents_nil(_ r: Recorder) {
    let p = NSItemProvider(contentsOf: nil)
    r.record("identifiers", p?.registeredTypeIdentifiers)
}
