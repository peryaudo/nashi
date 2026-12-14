// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_suggested_name_default(_ r: Recorder) {
    r.record("empty", NSItemProvider().suggestedName)
    r.record("object", NSItemProvider(object: "x" as NSString).suggestedName)
}
