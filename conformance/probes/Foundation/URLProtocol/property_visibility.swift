// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_property_visibility(_ r: Recorder) {
    let request = NSMutableURLRequest(url: URL(string: "https://example.invalid/resource")!)
    let key = "X-Probe-Hidden-Key"
    let marker = "protocol-property-marker"
    request.setValue("visible", forHTTPHeaderField: "X-Probe-Control")
    URLProtocol.setProperty(marker, forKey: key, in: request)
    let bridged = request as URLRequest
    r.record("objectDescriptionMentionsKey", request.description.contains(key))
    r.record("objectDescriptionMentionsValue", request.description.contains(marker))
    r.record("valueDescriptionMentionsKey", String(describing: bridged).contains(key))
    r.record("valueDescriptionMentionsValue", String(describing: bridged).contains(marker))
    r.record("headers", bridged.allHTTPHeaderFields)
    for (name, mirror) in [("object", Mirror(reflecting: request)), ("value", Mirror(reflecting: bridged))] {
        let visible = mirror.children.contains { child in
            child.label == key || String(describing: child.value).contains(marker)
        }
        r.record(name + "MirrorMentionsProperty", visible)
    }
}
