// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_e_copy_credential(_ r: Recorder) {
    let value = URLCredential(user: "u", password: "p", persistence: .forSession)
    let copy = value.copy() as? URLCredential
    r.record("sameObject", copy === value)
    r.record("equal", copy == value)
    r.record("class", copy.map { String(describing: type(of: $0)) })
    r.record("objectiveCClass", copy.map { NSStringFromClass(type(of: $0)) })
}
