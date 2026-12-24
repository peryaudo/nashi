<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CryptoKit/Hashes

What the area leaves out. The memo is `docs/spec/CryptoKit/Hashes.md`. Every public probe passes. None of the members
under the first two headings is declared, so an app that names one does not compile.

## Members of the area's types

- The `RawSpan` family: `HashFunction.update(bytes:)` and `hash(bytes:)`, `HMAC.update(bytes:)`,
  `HMAC.authenticationCode(for:using:)` with a `RawSpan`, `SymmetricKey.init(copying:)`,
  `init(copyingWithZeroing:)`, `init(size:initializingWith:)` and `SymmetricKey.bytes`. Several are later than the
  oracle's iOS.
- The type names `SHA2_256`, `SHA2_384` and `SHA2_512`.

## Other parts of the framework

- `SHA3_256`, `SHA3_384`, `SHA3_512` and their digests (later than iOS 13; iOS 26).
- `AES`, `ChaChaPoly`, `HKDF`, `HPKE`, the elliptic curves, `SharedSecret` and key agreement, key encapsulation and
  `MLKEM`/`XWing`, `MLDSA`, `SecureEnclave`, `CryptoKitError`, `CryptoKitASN1Error` and the protocols they use.

## Declared, and traps

- `Digest.description` for a digest type an app declares. The five digests of the framework answer.
- `MessageAuthenticationCode.description` for a code type an app declares. `HashedAuthenticationCode` answers.
- Review finding open, not verified against the oracle: `docs/spec/CryptoKit/Hashes.md`:146: Whether a source file that imports only CryptoKit, without Foundation, can name Data and pass it to HashFunction.hash(data:) is not verified against the oracle.
