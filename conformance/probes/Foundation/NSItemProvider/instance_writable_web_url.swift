// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_instance_writable_web_url(_ r: Recorder) {
    let value: any NSItemProviderWriting = NSURL(string: "https://example.com/a")!
    r.record("identifiers", value.writableTypeIdentifiersForItemProvider)
}
