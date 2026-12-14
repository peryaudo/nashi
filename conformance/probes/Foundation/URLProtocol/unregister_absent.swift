// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class UnregisteredProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_unregister_absent(_ r: Recorder) {
    let kind: AnyClass = UnregisteredProbeProtocol.self
    URLProtocol.unregisterClass(kind)
    r.record("returned", true)
}
