// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_mirror_reserved_text(_ r: Recorder) {
    let m = URLQueryItem(name: "a b", value: "c&d=e").customMirror
    r.record("labels", m.children.map { $0.label })
    r.record("values", m.children.map { String(describing: $0.value) })
    r.record("displayStyle", m.displayStyle.map { String(describing: $0) })
}
