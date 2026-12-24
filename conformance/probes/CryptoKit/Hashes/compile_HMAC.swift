// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_compile_HMAC(_ r: Recorder) {
    func sendable<T: Sendable>(_: T.Type) {}
    func code<M: MessageAuthenticationCode>(_ value: M) {
        sendable(M.self)
        let _: any ContiguousBytes = value
        let _: any CustomStringConvertible = value
        let _: any Hashable = value
        let _: [UInt8] = value.filter { _ in true }
        let _: Int = value.byteCount
        let _: String = value.description
        let _: Bool = value == value
        let _: Bool = value == [UInt8]()
        let _: Array<UInt8>.Iterator = value.makeIterator()
    }
    sendable(HMAC<SHA256>.self)
    sendable(HashedAuthenticationCode<SHA256>.self)
    let _: () -> Void = {
        let key: HMAC<SHA256>.Key = SymmetricKey(size: .bits256)
        var hmac = HMAC<SHA256>(key: key)
        hmac.update(data: Data())
        let mac: HMAC<SHA256>.MAC = hmac.finalize()
        let full: HashedAuthenticationCode<SHA256> = HMAC<SHA256>.authenticationCode(for: Data(), using: key)
        let _: Bool = HMAC<SHA256>.isValidAuthenticationCode(mac, authenticating: Data(), using: key)
        [UInt8]().withUnsafeBytes { raw in
            let _: Bool = HMAC<SHA256>.isValidAuthenticationCode(full, authenticating: raw, using: key)
        }
        let _: Bool = HMAC<SHA256>.isValidAuthenticationCode([UInt8](), authenticating: Data(), using: key)
        var other = Hasher()
        mac.hash(into: &other)
        let _: Int = mac.withUnsafeBytes { $0.count }
        code(mac)
    }
    r.record("compiled", true)
}
