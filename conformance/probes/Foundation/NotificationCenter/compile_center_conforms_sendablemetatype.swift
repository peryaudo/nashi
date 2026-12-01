// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_center_conforms_sendablemetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NotificationCenter.self))
}
