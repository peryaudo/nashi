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
  `errSecDuplicateItem` and `errSecParam`. No function returns another number.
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

## Probes left failing

The first recording was made by a host that may not use the keychain, so it answers nothing about these calls (memo,
"Oracle run"). They wait for a recording by the host that may. Six also trap on an input of the next section: `delete_several_items`,
`malformed_unknown_class_or_key` (a class that is none), `return_persistent_ref`, `return_ref`,
`update_query_with_extras` and `value_data_in_query`.

- `Security/GenericPasswords/accessibility_default`
- `Security/GenericPasswords/accessibility_mismatch`
- `Security/GenericPasswords/accessibility_unknown_string`
- `Security/GenericPasswords/accessibility_values`
- `Security/GenericPasswords/add_absent_service_or_account`
- `Security/GenericPasswords/add_class_only`
- `Security/GenericPasswords/add_empty_data`
- `Security/GenericPasswords/add_second_same_keys`
- `Security/GenericPasswords/add_with_return_keys`
- `Security/GenericPasswords/add_without_data`
- `Security/GenericPasswords/delete_several_items`
- `Security/GenericPasswords/letter_case`
- `Security/GenericPasswords/malformed_limit_or_return_value`
- `Security/GenericPasswords/malformed_missing_class`
- `Security/GenericPasswords/malformed_unknown_class_or_key`
- `Security/GenericPasswords/malformed_value_types`
- `Security/GenericPasswords/match_all_with_data`
- `Security/GenericPasswords/match_limit_shapes`
- `Security/GenericPasswords/match_limit_single_item`
- `Security/GenericPasswords/match_order_after_update`
- `Security/GenericPasswords/missing_item`
- `Security/GenericPasswords/query_breadth`
- `Security/GenericPasswords/result_after_failure`
- `Security/GenericPasswords/return_attributes_only`
- `Security/GenericPasswords/return_data_and_attributes`
- `Security/GenericPasswords/return_data_only`
- `Security/GenericPasswords/return_keys_as_numbers`
- `Security/GenericPasswords/return_no_key`
- `Security/GenericPasswords/return_persistent_ref`
- `Security/GenericPasswords/return_ref`
- `Security/GenericPasswords/search_result_casts`
- `Security/GenericPasswords/update_item`
- `Security/GenericPasswords/update_query_with_extras`
- `Security/GenericPasswords/update_second_dictionary`
- `Security/GenericPasswords/update_several_items`
- `Security/GenericPasswords/update_to_taken_pair`
- `Security/GenericPasswords/value_data_in_query`

## Inputs that trap until recorded

- `kSecReturnRef` or `kSecReturnPersistentRef` set.
- `kSecValueData` in a search, update or delete query.
- `kSecMatchLimit` in an update or delete query.
