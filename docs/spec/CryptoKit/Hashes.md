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

## Observed

The answers to what the documentation leaves open, each with the public probe that shows it.

- U1. A digest's `description`, also as `String(describing:)` and in interpolation, is `<name> digest: <hex>`,
  with the names `SHA256`, `SHA384`, `SHA512`, `SHA1` and `MD5` and two lower-case hex digits for each byte
  (`sha256_digest_description`, `sha384_sha512_digest_description`, `insecure_digest_description`). swift-crypto
  writes the digest type's name instead [o-digest].
- U2. A code's is `HMAC with <name>: <hex>`, with `SHA1` and `MD5` for the `Insecure` functions
  (`sha2_code_description`, `insecure_code_description`).
- U3. `byteCount` and `blockByteCount`: SHA-256 32 and 64, SHA-384 48 and 128, SHA-512 64 and 128, SHA-1 20 and
  64, MD5 16 and 64. A digest's and a code's counts are the function's `byteCount` (`byte_counts`).
- U4. After `finalize()` a hasher and an `HMAC` go on from their state; finalizing twice gives the same
  (`hasher_used_after_finalize`, `hmac_used_after_finalize`).
- U5. Copies are independent (`copied_hasher_state`, `copied_hmac_state`).
- U6. No update, an empty one and an empty raw buffer give the digest of no bytes; input by parts and every kind
  of container give the one of the whole input (`empty_parts`, `parts_across_block_sha256`,
  `parts_across_block_sha384_sha512`, `parts_across_block_insecure`, `input_container_kinds`,
  `hmac_parts_match_one_call`).
- U7. A digest or code equals the same bytes alone: not one changed byte, a prefix, a longer or an empty value
  (`digest_equality_same_type`, `digest_equality_with_bytes`, `code_equality_with_code_and_bytes`).
- U8. Equal digests and equal codes are one member of a `Set` (`equal_values_in_set`).
- U9. `HMAC` takes keys of every length recorded so far, the empty one too, as RFC 2104 says
  (`hmac_sha256_key_lengths`, `hmac_sha384_key_lengths`, `hmac_sha512_key_lengths`, `hmac_sha1_key_lengths`,
  `hmac_md5_key_lengths`, `hmac_sha384_md5_codes`, `hmac_empty_key`). Each function's lengths go around and over
  its block.
- U10. Bit counts 8 and 16 are accepted (`key_size_of_eight_bits`, `key_size_of_sixteen_bits`); see "Ended the
  process".
- U11. A random key has the size's `bitCount`, and two differ (`random_key_of_size`, `key_size_constants`).
- U12. `isValidAuthenticationCode` is true for the code of that key and data alone (`validate_code_value`,
  `validate_code_over_raw_buffer`, `validate_code_as_bytes`).
- U13. Keys of the same bytes are equal, but two empty keys are not (`key_equality`, `key_from_bytes`).

## Probes

The probes are under `conformance/probes/CryptoKit/Hashes/`: 9 compile probes and 41 others. The holdout covers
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
| U9 | `hmac_sha256_key_lengths`, `hmac_sha512_key_lengths`, `hmac_sha1_key_lengths`, `hmac_sha384_key_lengths`, `hmac_md5_key_lengths`, `hmac_sha384_md5_codes`, `hmac_empty_key` |
| U10 | `key_size_of_eight_bits`, `key_size_of_sixteen_bits` |
| U11 | `random_key_of_size`, `key_size_constants` |
| U12 | `validate_code_value`, `validate_code_over_raw_buffer`, `validate_code_as_bytes` |
| U13 | `key_equality`, `key_from_bytes` |

The multi-region input of `input_container_kinds` is a `DataProtocol` type of the probe's own, since the target's
Foundation does not make `DispatchData` conform to `DataProtocol`.

## Not probed

- The `description` of a `Digest` type an app declares: it traps. A digest of each of the five types, iterated or
  compared, would not settle it; a probe that declares its own conforming type and records its `description` would.
  The same holds for a `MessageAuthenticationCode` type an app declares.
- `HMAC` over a `HashFunction` an app declares whose digest is longer than its block: Nashi pads nothing and
  computes RFC 2104 with the digest as the key. A probe with such a type would settle it.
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
`key_size_of_eight_bits` and `key_size_of_sixteen_bits` record the accepted sizes nearest to 0 and 12. Nashi traps
on every bit count that is not a positive multiple of 8 (`CryptoKitKeySizeTests`).

## Compile probes

`api-docs/CryptoKit.json` names `CryptoKit/Hashes/compile_protocols`, `compile_SHA256`, `compile_SHA384`,
`compile_SHA512`, `compile_Insecure`, `compile_SHA1`, `compile_MD5`, `compile_SymmetricKey` and `compile_HMAC`.
