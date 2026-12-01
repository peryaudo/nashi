// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_name_conforms_rawrepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSNotification.Name.self))
}
