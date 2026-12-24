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
  Which of them the returned attributes of an item carry anyway is for the oracle (memo, Q6).
- The deprecated `kSecAttrAccessibleAlways` and `kSecAttrAccessibleAlwaysThisDeviceOnly`.

## Search and use keys

- Every `kSecMatch…` key but `kSecMatchLimit`, among them `kSecMatchItemList`, `kSecMatchCaseInsensitive`; every
  `kSecUse…` key; `kSecValueRef`, `kSecValuePersistentRef`. A persistent reference that the area returns can therefore
  not be turned back into an item.

## Functions and codes

- `SecCopyErrorMessageString(_:_:)`, and every `errSec…` constant but `errSecSuccess`, `errSecItemNotFound`,
  `errSecDuplicateItem` and `errSecParam`. A function may still return another of those numbers where the oracle records it.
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
