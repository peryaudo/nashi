// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_object_identifiers_attributed_string(_ r: Recorder) {
    let value = NSAttributedString(string: "hello")
    r.record("identifiers", NSItemProvider(object: value).registeredTypeIdentifiers)
}
