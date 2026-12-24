<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: Security/GenericPasswords

What the area leaves out. The memo is `docs/spec/Security/GenericPasswords.md`. None of the members below is declared, so
an app that names one does not compile. A query that carries one of these keys or classes as a raw string traps, naming
the function and the key.

## Item classes

- `kSecClassInternetPassword`, `kSecClassCertificate`, `kSecClassKey`, `kSecClassIdentity`, and the attributes only they
  have (`kSecAttrServer`, `kSecAttrProtocol`, `kSecAttrKeyType` and the rest).

## Attributes of a generic password

- `kSecAttrAccessGroup`, `kSecAttrSynchronizable`, `kSecAttrSynchronizableAny`, `kSecAttrAccessControl`, `kSecAttrAccess`,
  `kSecAttrCreationDate`, `kSecAttrModificationDate`, `kSecAttrDescription`, `kSecAttrComment`, `kSecAttrCreator`,
  `kSecAttrType`, `kSecAttrLabel`, `kSecAttrIsInvisible`, `kSecAttrIsNegative`, `kSecAttrGeneric`,
  `kSecAttrSyncViewHint`, `kSecAttrPersistentReference`, `kSecAttrPersistantReference`.
  Some of them are in a result's attributes anyway (below).
- The deprecated `kSecAttrAccessibleAlways` and `kSecAttrAccessibleAlwaysThisDeviceOnly`.

## Search and use keys

- Every `kSecMatch…` key but `kSecMatchLimit`, among them `kSecMatchItemList`, `kSecMatchCaseInsensitive`; every
  `kSecUse…` key; `kSecValueRef`, `kSecValuePersistentRef`. A persistent reference that the area returns can therefore
  not be turned back into an item.

## Functions and codes

- `SecCopyErrorMessageString(_:_:)`, and every `errSec…` constant but `errSecSuccess`, `errSecItemNotFound`,
  `errSecDuplicateItem` and `errSecParam`. The calls also return -25303 and -25306, whose constants are not declared.
- The rest of the Security framework (certificates, trust, keys, access control, random bytes, …).

## Outside this module

- `kCFBooleanTrue` and `kCFBooleanFalse` belong to CoreFoundation, which does not declare them. Apps write them as the
  value of the return keys; `true` and `false` work.
- On iOS an app may reach these functions through other imports than `import Security`. Here only `import Security`
  gives them.

## Behavior

- No encryption at rest and no effect of the lock state: the target has neither a lock nor a passcode. Accessibility is
  stored and returned, nothing more.
- No sharing between apps.

## Keys of a result that are not members

A result carries `agrp`, `sha1`, `sync`, `musr`, `tomb`, `accc`, `cdat`, `mdat`, and with a reference `UUID` or `persistref`, as the
simulator's does. Their contents are Nashi's own (the memo, "On the target"), `accc` is an object with no member, and a
query or second dictionary that names one of them traps.

## Open, not verified against the oracle

- Whether a negative match limit over a single match gives an array or the value, and what negative limits far from
  zero (`Int32.min`, `Int.min`, -4294967297) give. `match_all_with_data` records them; the oracle has not answered
  those records yet.

## Probes left failing

None.
