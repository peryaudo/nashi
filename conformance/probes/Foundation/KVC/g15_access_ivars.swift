// SPDX-License-Identifier: Apache-2.0
// G15: accessInstanceVariablesDirectly by default and overridden.
import Foundation
import ProbeKit

private final class Plain: NSObject {}
private final class Off: NSObject {
    override class var accessInstanceVariablesDirectly: Bool { false }
}

func probe_Foundation_KVC_g15_access_ivars(_ r: Recorder) {
    r.record("nsobject", NSObject.accessInstanceVariablesDirectly)
    r.record("subclass", Plain.accessInstanceVariablesDirectly)
    r.record("overridden", Off.accessInstanceVariablesDirectly)
}
