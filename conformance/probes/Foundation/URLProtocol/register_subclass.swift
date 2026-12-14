// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class RegisterProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_register_subclass(_ r: Recorder) {
    let kind: AnyClass = RegisterProbeProtocol.self
    defer { URLProtocol.unregisterClass(kind) }
    r.record("registered", URLProtocol.registerClass(kind))
}
