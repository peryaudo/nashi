// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ReregisterProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_unregister_then_register(_ r: Recorder) {
    let kind: AnyClass = ReregisterProbeProtocol.self
    defer { URLProtocol.unregisterClass(kind) }
    r.record("first", URLProtocol.registerClass(kind))
    URLProtocol.unregisterClass(kind)
    r.record("afterUnregister", URLProtocol.registerClass(kind))
}
