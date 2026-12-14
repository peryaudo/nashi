// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class RegisterTwiceProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_register_twice(_ r: Recorder) {
    let kind: AnyClass = RegisterTwiceProbeProtocol.self
    defer { URLProtocol.unregisterClass(kind) }
    r.record("first", URLProtocol.registerClass(kind))
    r.record("second", URLProtocol.registerClass(kind))
}
