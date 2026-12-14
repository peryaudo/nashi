// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_register_base(_ r: Recorder) {
    let kind: AnyClass = URLProtocol.self
    defer { URLProtocol.unregisterClass(kind) }
    r.record("registered", URLProtocol.registerClass(kind))
}
