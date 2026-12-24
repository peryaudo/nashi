// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_sha384_sha512_digest_description(_ r: Recorder) {
    r.record("sha384", SHA384.hash(data: Data("abc".utf8)).description)
    r.record("sha512", SHA512.hash(data: Data("abc".utf8)).description)
}
