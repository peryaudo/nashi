// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_compile_Insecure(_ r: Recorder) {
    func sendable<T: Sendable>(_: T.Type) {}
    sendable(Insecure.self)
    r.record("compiled", true)
}
