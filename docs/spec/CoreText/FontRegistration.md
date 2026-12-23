<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/FontRegistration

Spec memo for the font manager of Core Text: registering and unregistering font files, the names it then offers,
and its errors. Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-23): written from the documentation, the goldens of CoreText/LineMeasure and those of
this area.

## Sources

Read 2026-12-23, at most one page per second, the reference pages as their DocC data. `CT` is
`https://developer.apple.com/documentation/coretext`.

| Tag | Page |
|---|---|
| [regs] | CT/ctfontmanagerregisterfonturls(_:_:_:_:) |
| [unregs] | CT/ctfontmanagerunregisterfonturls(_:_:_:) |
| [reg] | CT/ctfontmanagerregisterfontsforurl(_:_:_:) |
| [unreg] | CT/ctfontmanagerunregisterfontsforurl(_:_:_:) |
| [graphics] | CT/ctfontmanagerregistergraphicsfont(_:_:), CT/ctfontmanagerunregistergraphicsfont(_:_:) |
| [ps], [fam] | CT/ctfontmanagercopyavailablepostscriptnames(), CT/ctfontmanagercopyavailablefontfamilynames() |
| [scope] | CT/ctfontmanagerscope |
| [error] | CT/ctfontmanagererror, its case pages and init(rawvalue:) |
| [domain], [urlskey] | CT/kctfontmanagererrordomain, CT/kctfontmanagererrorfonturlskey |

## Scope

The entries of area `CoreText/FontRegistration` in `api-docs/CoreText.json`: the two calls that take an array of
URLs, the two lists of names, `CTFontManagerError` and the two error constants.
`CTFontManagerRegisterFontsForURL`, `CTFontManagerUnregisterFontsForURL` and `CTFontManagerScope` have their entries
in [LineMeasure](LineMeasure.md); their behavior beyond one file in the process scope belongs to this memo.
`CFArray` and `CFURL` are LineMeasure's (`CFArray` is `NSArray`, `CFURL` is `URL` here).

`CGFont` is not declared, so `CTFontManagerRegisterGraphicsFont` and `CTFontManagerUnregisterGraphicsFont`
[graphics] are [gaps](../../known-gaps/CoreText/FontRegistration.md).

## Documented behavior

- D1. `CTFontManagerRegisterFontURLs` takes an array of file URLs of fonts or collections (TTC, OTC), a scope, a
  flag `enabled` and an optional handler, and returns nothing. Registered fonts take part in font descriptor matching
  in the calling process. A registered file should not be moved or renamed. [regs]
- D2. `enabled` says whether the fonts are offered to descriptor matching and to `CTFontManagerRequestFonts`. [regs]
- D3. The handler is called when errors arise and on completion, possibly several times. It receives an array of
  errors, empty when there is none, and `done`, true when the operation has finished. Returning false stops the
  operation. An error names the failing files under `kCTFontManagerErrorFontURLsKey`. [regs] [unregs] [urlskey]
  The registration page speaks of an array of font descriptors under that key and also of URLs; the key's page and
  the unregistration page say URLs.
- D4. `CTFontManagerUnregisterFontURLs` takes the URLs, the scope, which should be the one of the registration, and
  the handler. Unregistered fonts leave descriptor matching. The page says that on iOS it is for fonts registered
  with `CTFontManagerRegisterFontsForURL` or `...ForURLs`. [unregs]
- D5. `CTFontManagerRegisterFontsForURL` and `CTFontManagerUnregisterFontsForURL` answer true on success and false
  otherwise, and fill the error pointer on failure. [reg] [unreg]
- D6. `CTFontManagerScope` sets who sees a registration and how long it lasts; on iOS a user session is the current
  booted session. [scope] On iOS a persistently registered font is not offered to other processes by itself; they ask
  with `CTFontManagerRequestFonts`. [regs]
- D7. `CTFontManagerCopyAvailablePostScriptNames` gives the unique PostScript names of the available fonts.
  `CTFontManagerCopyAvailableFontFamilyNames` gives the names of the visible families, sorted for display. Both are
  arrays of strings. [ps] [fam]
- D8. An error of the domain `kCTFontManagerErrorDomain` has a code that is a `CTFontManagerError`. [domain]

The cases of `CTFontManagerError` [error]:

| Case | Meaning |
|---|---|
| `fileNotFound` | no file at the URL |
| `insufficientPermissions` | the file may not be accessed |
| `unrecognizedFormat` | unknown or unsupported format |
| `invalidFontData` | font data that could harm the system |
| `alreadyRegistered` | already registered in that scope |
| `exceededResourceLimit` | a system limit |
| `assetNotFound` | no such asset |
| `notRegistered` | not registered in that scope |
| `inUse` | in use, cannot be unregistered |
| `systemRequired` | required by the system, cannot be unregistered |
| `registrationFailed` | unexpected failure of the font provider |
| `missingEntitlement` | the provider lacks an entitlement |
| `insufficientInfo` | a descriptor does not name a file |
| `cancelledByUser` | cancelled by the user |
| `duplicatedName` | a font of the same name exists |
| `invalidFilePath` | the file is not in the app's bundle or an on-demand resource |
| `unsupportedScope` | the scope is not supported |

No page read gives the raw values. No rule generates them, so the domain must be recorded whole: the `rawValue` of
all 17 cases.

## Oracle answers (from CoreText/LineMeasure)

Goldens in `conformance/goldens/CoreText/LineMeasure/`.

- O1. `registration_results`, process scope: a first registration of a Liberation Sans file returns true and fills
  no error; a file already registered, a missing file and a file that is no font give false with the error filled.
- O2. `registration_error_details`: those three errors have the domain
  `com.apple.CoreText.CTFontManagerErrorDomain` and the codes 105, 101 and 104, in that order.
- O3. `scope_values`: `none` 0, `process` 1, `persistent` 2, `user` 2; `init(rawValue:)` gives a value for 0 to 5 and
  `UInt32.max`.
- O4. `line_unregistered_file_kerning`: `LiberationSans` is not found by name before its file is registered.

## Rules for the probes

- Test fonts of `conformance/fonts/` only. Register only the Liberation Sans files: the oracle's app names the BIZ
  files in `UIAppFonts`, so they are registered already, and unregistering one would change other probes.
  How a probe finds the files is in [LineMeasure](LineMeasure.md), "How the public probes find the font".
- Every probe undoes each registration it made, in every scope it used, before it ends, whatever the answers. A
  persistent registration outlives the process: unregister at the start too.
- Of the two lists record only whether `LiberationSans`, `LiberationSans-Bold`, `Liberation Sans` and the BIZ names
  are in them, how often each occurs, differences of counts, and which of two test names comes first. Never a
  list or a total.
- Of a URL record the last path component or its index in the input, never a path. Of an error record domain, code
  and the keys of `userInfo`. The localized description and failure reason are recorded under the run's standing
  language (`en_US_POSIX`), which fixes them for the process; a word that holds a path is replaced by `<path>`.
- A handler may run after the call returns or on another thread: wait for `done` with a time limit, and record
  whether it had been called when the call returned.

## Oracle answers

Goldens in `conformance/goldens/CoreText/FontRegistration/`; each answer names the probe of that name. All errors
below, but the POSIX one, have the domain `com.apple.CoreText.CTFontManagerErrorDomain` (`error_constants`, the
text of `kCTFontManagerErrorDomain`; `kCTFontManagerErrorFontURLsKey` is `CTFontManagerErrorFontURLs`) and hold
under that key an array of URLs, one but for the persistent array calls (U18).

The localized description of the codes 101, 104, 105, 305 and 307 is "Font registration was unsuccessful." from a
registration and "Font unregistration was unsuccessful." from an unregistration, the latter also for 201; these
errors have no failure reason (`register_array_*`, `unregister_array_not_registered`, `copy_with_same_name`,
`scope_*`). For 302 see U18.

Values

- U1. The raw values are 101 to 107 for the first seven cases of the table above, 201 to 203 for the next three and
  301 to 307 for the last seven (`error_raw_values`). `init(rawValue:)` gives a value that keeps the number for
  every integer tried: -5 to 1000, `Int.min` and `Int.max` (`error_raw_value_init`).
- U2. Above.

The handler

- U3. One call, `done` true, before the call returns, on the calling thread; no errors for good files
  (`register_array_one_file`, `register_array_two_files`, `register_array_handler_thread`,
  `unregister_array_two_files`). An empty array, registering or unregistering: one error of `NSPOSIXErrorDomain`
  22 with no `userInfo` in the scopes `none`, `process` and raw value 3, and no error in the persistent scope
  (`register_array_empty`).
- U4. The good file is registered; still one call (`register_array_one_missing`).
- U5. The returned value changes nothing: a good file after a bad one is registered either way
  (`register_handler_false_bad_first`, `register_handler_true_bad_first`, the two `two_bad` probes).
- U6. A nil handler still registers and unregisters (`register_array_nil_handler`, `unregister_array_nil_handler`).
- U7. But for the persistent array calls (U18), one error for each failing URL, in the order of the input, each
  with its one URL (`error_urls_same_cause`, `error_urls_mixed_causes`).

Registration

- U8. Array and single-URL calls give the same code: missing file 101; text file, empty file or directory 104;
  the same file again, also twice in one array, 105; unregistering what is not registered 201
  (`register_array_*`, `unregister_array_not_registered`).
- U9. A copy of a registered font at another path: 305. Unregistering the original succeeds and removes the name;
  unregistering the copy then answers 201 (`copy_with_same_name`).
- U10. With `enabled` false the font is found by name and listed, and registering it again with true answers 105;
  unregistration succeeds (`disabled_registration`).
- U11. An `https:` URL: 101, in both calls (`non_file_url`).
- U12. With a nil error pointer the call returns false (`nil_error_pointer_failure`). A successful call leaves what
  the pointer held (`error_pointer_prefilled_on_success`).

Unregistration

- U13. After a registration it succeeds and the name is gone; a second time, a file never registered, a missing
  file, a text file and a symbolic link to the registered file give 201, and the registration stays. A file
  deleted after its registration still unregisters (`unregister_*`).
- U14. Registrations are not counted: one unregistration removes the font (`unregister_after_double_registration`).
- U15. A font made before keeps its name and widths (`font_kept_after_unregistration`).
- U16. The array and single-URL calls undo each other (`mixed_array_then_single`, `mixed_single_then_array`).
- U17. Registering again succeeds (`register_again_after_unregister`).

Scopes

- U18. `none` and `process` are accepted. `persistent` is refused: the single-URL calls answer 307, also for a
  missing file and a text file. The array calls answer one error of 302 holding every URL; its description is "The
  file could not be processed because the provider does not have a necessary entitlement.", with "2 files" or
  "3 files" in place of "The file" for two or three, and its failure reason is the unsuccessful sentence above.
  The raw values 3, 4, 5 and `UInt32.max` are refused with 307 by all four calls, one error for each URL
  (`scope_*`, `register_array_*`).
- U19. `none` and `process` undo each other's registrations (`cross_scope_*`). A registration in `process` is not
  undone by `persistent`, which answers 307; after a refused persistent registration `process` unregistration
  answers 201 (`cross_scope_*`, `both_scopes`).
- U20. A file outside the bundle registers in the process scope and answers 307 in the persistent one
  (`outside_bundle_*`).

The lists

- U21. A registered face adds its PostScript name and its family name, each once; two faces of one family add the
  family once; unregistration removes them (`list_names_single_face`, `list_family_both_faces`).
  The PostScript names have `LiberationSans` before `LiberationSans-Bold`, also with the bold file first in the
  array, and the family names `BIZ UDGothic` before `Liberation Sans` (`list_family_both_faces`).
- U22. The fonts of `UIAppFonts` are listed (`list_bundled_app_fonts`).
- U23. A font registered with `enabled` false is listed (`disabled_registration`); a persistent registration is
  refused, so it adds nothing (`scope_persistent`).

## Asked, not yet answered

The goldens predate these records; the target's present choice is named with each.

- Unregistering a URL that is not a file URL, in both calls (`non_file_url`). The target answers 201.
- The registered file again through a symbolic link and through a path with `./`, and unregistration through the
  latter (`unregister_through_symlink`). The target compares the path text: registering answers 305 and
  unregistering 201.
- A file that may not be read (`register_array_text_file`). The target answers 102 (D8's
  `insufficientPermissions`) with the unsuccessful sentence of the call as its description.

## Not probed

The target's choice is named with each; the inputs given would settle it.

- The order of the lists beyond the two pairs of U21. The target sorts by `String` order; only registered fonts
  are listed. Record names that differ in letter case or hold digits.
- A scope of a raw value from 6 to `UInt32.max` - 1: the target answers 307, as for the sampled values.
- An empty array in a scope of raw value 4 or more: the target gives the POSIX error, as for 3.
- The persistent array calls with four or more URLs, or one URL twice: the target counts the URLs of the array.
- The raw value 3 or more with a missing file or a file that is no font: the target answers for the scope.
- Unregistering a BIZ file of `UIAppFonts`: it would change the other probes of the run. A separate app with its own
  `UIAppFonts` font would settle it.
- Collections (TTC, OTC) (D1): there is no test collection.
