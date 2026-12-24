// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_compile_SymmetricKey(_ r: Recorder) {
    func sendable<T: Sendable>(_: T.Type) {}
    func equatable<T: Equatable>(_: T.Type) {}
    sendable(SymmetricKeySize.self)
    sendable(SymmetricKey.self)
    equatable(SymmetricKey.self)
    let _: () -> Void = {
        let size = SymmetricKeySize(bitCount: 128)
        let _: Int = size.bitCount
        let _: [SymmetricKeySize] = [.bits128, .bits192, .bits256]
        let key = SymmetricKey(data: [UInt8]())
        let other = SymmetricKey(size: size)
        let _: Int = key.bitCount
        let _: Int = key.withUnsafeBytes { $0.count }
        let _: Bool = key == other
        let _: any ContiguousBytes = key
    }
    r.record("compiled", true)
}
