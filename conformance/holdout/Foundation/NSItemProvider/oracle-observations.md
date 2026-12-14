<!-- SPDX-License-Identifier: Apache-2.0 -->

# Ended the process

Oracle request `001797275156447-4045aaf1`.

- `alternate_extension_user_info_replaces_attributedContentText` read `NSExtensionItem.attributedContentText` after assigning an
  `NSAttributedString` containing “body” to `userInfo` under `NSExtensionItemAttributedContentTextKey`.
  The receiver previously had the property set through its setter,
  then an unrelated user-info dictionary. The getter ended the
  process with an unrecognized selector for bytes. When assigning
  a keyed dictionary, use the representation exported by the
  property setter. The repaired probe transfers that representation
  from a donor item. The public set covers the corresponding
  dictionary assignment before the getter.

- `alternate_extension_user_info_replaces_attributedTitle` read `NSExtensionItem.attributedTitle` after assigning an
  `NSAttributedString` containing “heading” to `userInfo` under `NSExtensionItemAttributedTitleKey`.
  The receiver previously had the property set through its setter,
  then an unrelated user-info dictionary. The getter ended the
  process with an unrecognized selector for bytes. When assigning
  a keyed dictionary, use the representation exported by the
  property setter. The repaired probe transfers that representation
  from a donor item. The public set covers the corresponding
  dictionary assignment before the getter.
