// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_mirror_empty(_ r: Recorder) {
    let m = URLComponents().customMirror
    r.record("labels", m.children.map { $0.label })
    r.record("values", m.children.map { String(describing: $0.value) })
}
