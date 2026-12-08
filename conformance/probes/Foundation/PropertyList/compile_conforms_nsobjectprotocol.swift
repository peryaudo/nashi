// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization: NSObjectProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_conforms_nsobjectprotocol(_ r: Recorder) {
    func requires<T: NSObjectProtocol>(_: T.Type) {}
    requires(PropertyListSerialization.self)
    r.record("compiled", true)
}
