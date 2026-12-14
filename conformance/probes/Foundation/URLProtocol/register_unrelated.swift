// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_register_unrelated(_ r: Recorder) {
    let kind: AnyClass = NSObject.self
    r.record("registered", URLProtocol.registerClass(kind))
}
