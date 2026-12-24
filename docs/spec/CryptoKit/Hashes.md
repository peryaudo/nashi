<!-- SPDX-License-Identifier: Apache-2.0 -->
# CryptoKit/Hashes

Spec memo for `HashFunction`, `SHA256`, `SHA384`, `SHA512`, `Insecure.SHA1`, `Insecure.MD5`, their digests,
`HMAC` with its code, and `SymmetricKey`. The observed answers are the goldens under `conformance/goldens/CryptoKit/Hashes/`. Where the
documentation or Apple's swift-crypto disagrees with the simulator, the simulator holds.

## Sources

Documentation, read 2026-12-24 in its JSON form under `https://developer.apple.com/tutorials/data/documentation/...`,
one page at a time. `C` stands for `https://developer.apple.com/documentation/cryptokit`.

| Tag | Page |
|---|---|
| [hf] | C/hashfunction and its member pages (`init()`, `hash(data:)`, `update(data:)`, `update(bufferpointer:)`, `finalize()`, `blockbytecount`) |
| [hashes] | C/sha256, C/sha384, C/sha512, C/insecure, C/insecure/sha1, C/insecure/md5 |
| [digest] | C/digest, its `bytecount`, `description` and `==` pages; C/sha256digest, C/sha384digest, C/sha512digest, C/insecure/sha1digest, C/insecure/md5digest |
| [hmac] | C/hmac and its `key`, `mac`, `init(key:)`, `update(data:)`, `finalize()`, `authenticationcode`, `isvalidauthenticationcode` pages |
| [code] | C/hashedauthenticationcode, C/messageauthenticationcode, their `bytecount`, `description` and `==` pages |
| [key] | C/symmetrickey, its `init(data:)`, `init(size:)`, `bitcount` pages; C/symmetrickeysize and `init(bitcount:)` |

Apple's official OSS, https://github.com/apple/swift-crypto (branch `main`, Apache-2.0), which has the same public
shape; its sources are cited for what the documentation leaves open, and they are not evidence of what CryptoKit
on iOS answers:

| Tag | File under `Sources/Crypto/` |
|---|---|
| [o-digest] | Digests/Digest.swift |
| [o-hash] | Digests/HashFunctions.swift |
| [o-hmac] | Message Authentication Codes/HMAC/HMAC.swift |
| [o-code] | Message Authentication Codes/MessageAuthenticationCode.swift |
| [o-key] | Keys/Symmetric/SymmetricKeys.swift |

## Scope

The types above and the members declared in `Sources/CryptoKit/Hashes.swift`, listed in
`api-docs/CryptoKit.json`. The rest is in [the gaps file](../../known-gaps/CryptoKit/Hashes.md). The item's goal
is that the digests and codes, their bytes, description and equality give what the oracle records, computed whole
and by parts, with at most 50 public probes.

The digests come from the system's libcrypto through `Sources/CryptoKit/Crypto/shim.h` (ADR-0313).

## Documented behavior

### Hash functions

- D1. `HashFunction` is a protocol for computing a digest of a fixed length from any number of bytes; it is
  `Sendable`. `SHA256`, `SHA384` and `SHA512` are SHA-2 with digests of 256, 384 and 512 bits; `Insecure.SHA1` and
  `Insecure.MD5` are SHA-1 and MD5, kept for old services [hf] [hashes].
- D2. `hash(data:)` takes any `DataProtocol` value and gives the digest of its bytes. The other way is `init()`,
  then `update(data:)` or `update(bufferPointer:)` for block after block, then `finalize()`. The documentation says
  not to update after finalizing and to make a new value for a new digest [hf].
- D3. `update(data:)` hands the regions of the value in order to `update(bufferPointer:)` [o-hash].
- D4. Every function has static `byteCount` and `blockByteCount`; the latter is in the protocol, available from
  iOS 13.2 [hf] [hashes]. The pages give no values.

### Digests

- D5. A digest conforms to `ContiguousBytes`, `CustomStringConvertible`, `Hashable`, `Sendable` and `Sequence` of
  `UInt8`, and has a static `byteCount` [digest].
- D6. `==` compares two digests of one type, or a digest with any `DataProtocol` value, by their bytes
  [digest] [o-digest].
- D7. Iterating a digest gives its bytes in order [o-digest].

### HMAC and keys

- D8. `HMAC<H>` computes a code from data and a `SymmetricKey` with the hash function `H`. It has the one-call
  `authenticationCode(for:using:)` and the three steps `init(key:)`, `update(data:)`, `finalize()`;
  `Key` is `SymmetricKey` and `MAC` is `HashedAuthenticationCode<H>` [hmac].
- D9. The construction is that of RFC 2104: a key longer than `H.blockByteCount` is replaced by its digest, then
  padded with zeros to the block; the code is `H((K ^ opad) || H((K ^ ipad) || data))`, ipad bytes 0x36, opad
  0x5c [o-hmac].
- D10. `isValidAuthenticationCode(_:authenticating:using:)` recomputes the code and compares. It takes the code as
  a `MAC` with data as `DataProtocol` or as a raw buffer, or as any `ContiguousBytes` with `DataProtocol` data
  (the last from iOS 13.2) [hmac] [o-hmac].
- D11. A code is a `MessageAuthenticationCode`: the conformances of a digest, an instance `byteCount`, and `==`
  with another code of its type or with `DataProtocol` bytes [code] [o-code].
- D12. `SymmetricKey(data:)` takes any `ContiguousBytes`; `init(size:)` makes a random key of that size;
  `bitCount` is its length in bits; keys are `Equatable` and `ContiguousBytes` [key] [o-key].
- D13. `SymmetricKeySize` has `bits128`, `bits192`, `bits256`, `bitCount` and `init(bitCount:)`, which the page
  offers for lengths beside the three [key]. In swift-crypto it requires a positive multiple of 8 [o-key].

## Unspecified: confirm with a probe

Each names the answers to tell apart.

- U1. `description` of each of the five digests (also as `String(describing:)` and in interpolation): the prefix,
  its spacing, the hex case, grouping and leading zeros. swift-crypto writes the type name `SHA256Digest`, a colon,
  a space and lower-case hex [o-digest]; a form such as `SHA256 digest: ...` would be another answer. Use an input
  whose digest has a byte below 0x10.
- U2. `description` of a code for several `H`: swift-crypto writes `HMAC with SHA256: <hex>` [o-code] [o-hmac];
  the alternatives are the type name (`HashedAuthenticationCode<SHA256>: ...`) or a form without the function. For
  `Insecure.SHA1` and `Insecure.MD5` record whether `Insecure.` appears.
- U3. The values of `byteCount` and `blockByteCount` of the five functions, the digests' `byteCount`, and the
  code's `byteCount`.
- U4. A hasher used on after `finalize()`: `update("a")`, `finalize()`, `update("b")`, `finalize()` compared with
  the digests of `a`, `ab` and `b`. Answers: it goes on from the state, it starts anew, or the process ends.
  `finalize()` twice in a row: equal or not. The same for `HMAC`.
- U5. Value semantics: copy a hasher (and an `HMAC`) after some input, feed the two different blocks, finalize
  both. Answers: independent, or one sees the other's input.
- U6. Parts: no update at all, an empty update and an empty raw buffer (`UnsafeRawBufferPointer(start: nil,
  count: 0)`) against `hash(data: Data())`; several updates across the block length (lengths block-1, block,
  block+1) against one call; `[UInt8]`, `Data` and a `Data` slice as input.
- U7. `digest == bytes` and `code == bytes` for the equal bytes, one byte changed, a prefix, a longer value and an
  empty value. Expected true only for the first.
- U8. Two equal digests (and codes) in a `Set`: count 1. The hash values themselves change between runs and are not
  to be recorded.
- U9. `HMAC` keys of 0 bytes, fewer than the block, the block, and block+1 and more, for SHA-256, SHA-512 and one
  `Insecure` function: the code, or the process ending for the empty key.
- U10. `SymmetricKeySize(bitCount:)` with 0, -8 and 12: a value (and which `bitCount`), or the process ending.
  A size that ends the process is recorded as that only, with its bounding case 8.
- U11. `SymmetricKey(size:)`: the key's `bitCount` and byte count; two keys of one size differ. The bytes are
  random and are not to be recorded.
- U12. `isValidAuthenticationCode` with each overload for the right code, a wrong key, changed data, and (for the
  `ContiguousBytes` one) a truncated, a longer and an empty code.
- U13. `SymmetricKey ==` for equal bytes, for bytes that differ in the last one, and for a prefix.
- U14. Whether `import CryptoKit` alone gives `Data` to the file, or `import Foundation` is needed: a compile
  diagnostic of a file that imports only CryptoKit and names `Data`.

## Probes

The probes are under `conformance/probes/CryptoKit/Hashes/`: 9 compile probes and 39 others. The holdout covers
behaviors of the public set with other inputs.

| Item | Public probes |
|---|---|
| D1 to D4 (digest bytes) | `sha256_digest_bytes`, `sha384_sha512_digest_bytes`, `insecure_digest_bytes` |
| D7 | `digest_iteration_order`, `code_iteration_order` |
| U1 | `sha256_digest_description`, `sha384_sha512_digest_description`, `insecure_digest_description` |
| U2 | `sha2_code_description`, `insecure_code_description` |
| U3 | `byte_counts` |
| U4 | `hasher_used_after_finalize`, `hmac_used_after_finalize` |
| U5 | `copied_hasher_state`, `copied_hmac_state` |
| U6 | `empty_parts`, `parts_across_block_sha256`, `parts_across_block_sha384_sha512`, `parts_across_block_insecure`, `input_container_kinds`, `hmac_parts_match_one_call` |
| U7 | `digest_equality_same_type`, `digest_equality_with_bytes`, `code_equality_with_code_and_bytes` |
| U8 | `equal_values_in_set` |
| U9 | `hmac_sha256_key_lengths`, `hmac_sha512_key_lengths`, `hmac_sha1_key_lengths`, `hmac_sha384_md5_codes`, `hmac_empty_key` |
| U10 | `key_size_of_eight_bits`, `key_size_of_sixteen_bits` |
| U11 | `random_key_of_size`, `key_size_constants` |
| U12 | `validate_code_value`, `validate_code_over_raw_buffer`, `validate_code_as_bytes` |
| U13 | `key_equality`, `key_from_bytes` |

The multi-region input of `input_container_kinds` is a `DataProtocol` type of the probe's own, since the target's
Foundation does not make `DispatchData` conform to `DataProtocol`.

## Not probed

- U14: the question is a compile diagnostic, and a probe that does not build would leave the area without an
  oracle answer. Every probe imports Foundation.
- U10 with a bit count of -8: not probed, since the refused sizes that were probed end the process.

## Ended the process

Observed by the oracle on 2026-12-24 (request 001798137292082-667e028b): the probe's process crashed. Each probe
made the call and then read `bitCount`; both are discarded.

| Call | Receiver and state | Input | Precondition |
|---|---|---|---|
| `SymmetricKeySize(bitCount:)` | an initializer, no state | 0 | `bitCount` is a positive multiple of 8 |
| `SymmetricKeySize(bitCount:)` | an initializer, no state | 12 | the same |

The precondition is the one swift-crypto states [o-key]; the two crashes and the recorded sizes agree with it.
`key_size_of_eight_bits` and `key_size_of_sixteen_bits` record the accepted sizes nearest to 0 and 12.

## Compile probes

`api-docs/CryptoKit.json` names `CryptoKit/Hashes/compile_protocols`, `compile_SHA256`, `compile_SHA384`,
`compile_SHA512`, `compile_Insecure`, `compile_SHA1`, `compile_MD5`, `compile_SymmetricKey` and `compile_HMAC`.
