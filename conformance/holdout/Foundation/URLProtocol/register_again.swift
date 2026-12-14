// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class RepeatedRegistrationProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_register_again(_ r: Recorder) {
    let kind: AnyClass = RepeatedRegistrationProbeProtocol.self
    defer { URLProtocol.unregisterClass(kind) }
    r.record("first", URLProtocol.registerClass(kind))
    r.record("second", URLProtocol.registerClass(kind))
}
