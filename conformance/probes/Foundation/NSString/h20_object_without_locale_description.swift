// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class OneDescription: NSObject {
    override var description: String { "plain" }
}

func probe_Foundation_NSString_h20_object_without_locale_description(_ r: Recorder) {
    r.record("value", NSString.localizedStringWithFormat("<%@>", OneDescription()) as String)
}
